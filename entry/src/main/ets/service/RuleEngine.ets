import { Device } from '../model/DeviceModels';
import { SensorState } from '../model/SensorModels';
import {
  AutomationRule,
  ConditionType,
  CompareOp,
  MatchMode,
  PropertyKeys,
  RuleCondition
} from '../model/RuleModels';

/**
 * 规则求值上下文：把设备快照、传感器快照、当前场景与时间打包给引擎
 */
export class EngineContext {
  devices: Device[];
  sensor: SensorState;
  activeSceneIds: string[];
  now: number;

  constructor(devices: Device[], sensor: SensorState, activeSceneIds: string[], now: number) {
    this.devices = devices;
    this.sensor = sensor;
    this.activeSceneIds = activeSceneIds;
    this.now = now;
  }

  findDevice(id: string): Device | undefined {
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].id === id) {
        return this.devices[i];
      }
    }
    return undefined;
  }

  get minutesOfDay(): number {
    const date = new Date(this.now);
    return date.getHours() * 60 + date.getMinutes();
  }

  sensorValue(key: string): number {
    if (key === PropertyKeys.TEMPERATURE) {
      return this.sensor.temperature;
    }
    if (key === PropertyKeys.HUMIDITY) {
      return this.sensor.humidity;
    }
    if (key === PropertyKeys.LUX) {
      return this.sensor.lux;
    }
    if (key === PropertyKeys.PM25) {
      return this.sensor.pm25;
    }
    return 0;
  }

  deviceValue(device: Device, key: string): number {
    if (key === PropertyKeys.BRIGHTNESS) {
      return device.brightness;
    }
    if (key === PropertyKeys.TARGET_TEMP) {
      return device.targetTemp;
    }
    if (key === PropertyKeys.OPEN_PERCENT) {
      return device.openPercent;
    }
    return 0;
  }

  isSceneActive(sceneId: string): boolean {
    return this.activeSceneIds.indexOf(sceneId) >= 0;
  }
}

/**
 * 规则引擎：纯函数式的条件判定，不修改任何状态，便于单元测试
 */
export class RuleEngine {
  static evaluate(rule: AutomationRule, ctx: EngineContext): boolean {
    if (rule.conditions.length === 0) {
      return false;
    }
    let matchedCount = 0;
    for (let i = 0; i < rule.conditions.length; i++) {
      if (RuleEngine.check(rule.conditions[i], ctx)) {
        matchedCount = matchedCount + 1;
      }
    }
    if (rule.matchMode === MatchMode.ANY) {
      return matchedCount > 0;
    }
    return matchedCount === rule.conditions.length;
  }

  static check(cond: RuleCondition, ctx: EngineContext): boolean {
    switch (cond.type) {
      case ConditionType.DEVICE_POWER: {
        const device = ctx.findDevice(cond.targetId);
        if (device === undefined) {
          return false;
        }
        return device.power === (cond.value > 0);
      }
      case ConditionType.DEVICE_VALUE: {
        const device = ctx.findDevice(cond.targetId);
        if (device === undefined) {
          return false;
        }
        return RuleEngine.compare(ctx.deviceValue(device, cond.property), cond.op, cond.value);
      }
      case ConditionType.SENSOR_RANGE: {
        return RuleEngine.compare(ctx.sensorValue(cond.property), cond.op, cond.value);
      }
      case ConditionType.TIME_RANGE: {
        const minutes = ctx.minutesOfDay;
        if (cond.startMinute <= cond.endMinute) {
          return minutes >= cond.startMinute && minutes <= cond.endMinute;
        }
        // 跨零点区间，如 22:00 - 06:00
        return minutes >= cond.startMinute || minutes <= cond.endMinute;
      }
      case ConditionType.PRESENCE: {
        return ctx.sensor.presence === (cond.value > 0);
      }
      case ConditionType.SCENE_ACTIVE: {
        return ctx.isSceneActive(cond.targetId);
      }
      default:
        return false;
    }
  }

  static compare(left: number, op: CompareOp, right: number): boolean {
    switch (op) {
      case CompareOp.GT:
        return left > right;
      case CompareOp.GE:
        return left >= right;
      case CompareOp.LT:
        return left < right;
      case CompareOp.LE:
        return left <= right;
      case CompareOp.EQ:
        return Math.abs(left - right) < 0.000001;
      default:
        return false;
    }
  }
}
