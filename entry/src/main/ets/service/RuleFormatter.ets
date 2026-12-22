import { Device } from '../model/DeviceModels';
import { Scene } from '../model/SceneModels';
import {
  ActionType,
  AutomationRule,
  CompareOp,
  ConditionType,
  MatchMode,
  PropertyKeys,
  RuleAction,
  RuleCondition
} from '../model/RuleModels';
import { DateUtil } from '../common/DateUtil';

/**
 * 规则文案格式化：把条件/动作对象翻译成人类可读的中文描述
 */
export class RuleFormatter {
  static deviceName(devices: Device[], id: string): string {
    for (let i = 0; i < devices.length; i++) {
      if (devices[i].id === id) {
        return devices[i].name;
      }
    }
    return '未知设备';
  }

  static sceneName(scenes: Scene[], id: string): string {
    for (let i = 0; i < scenes.length; i++) {
      if (scenes[i].id === id) {
        return '「' + scenes[i].name + '」';
      }
    }
    return '未知场景';
  }

  static opText(op: CompareOp): string {
    switch (op) {
      case CompareOp.GT:
        return '高于';
      case CompareOp.GE:
        return '不低于';
      case CompareOp.LT:
        return '低于';
      case CompareOp.LE:
        return '不高于';
      default:
        return '等于';
    }
  }

  static conditionText(cond: RuleCondition, devices: Device[], scenes: Scene[]): string {
    switch (cond.type) {
      case ConditionType.DEVICE_POWER:
        return RuleFormatter.deviceName(devices, cond.targetId) + (cond.value > 0 ? ' 已开启' : ' 已关闭');
      case ConditionType.DEVICE_VALUE:
        return RuleFormatter.deviceName(devices, cond.targetId) + ' ' +
          PropertyKeys.sensorLabel(cond.property) + ' ' + RuleFormatter.opText(cond.op) + ' ' +
          cond.value.toString() + PropertyKeys.sensorUnit(cond.property);
      case ConditionType.SENSOR_RANGE:
        return '室内' + PropertyKeys.sensorLabel(cond.property) + ' ' + RuleFormatter.opText(cond.op) + ' ' +
          cond.value.toString() + PropertyKeys.sensorUnit(cond.property);
      case ConditionType.TIME_RANGE:
        return '时间处于 ' + DateUtil.minutesToLabel(cond.startMinute) + ' - ' +
          DateUtil.minutesToLabel(cond.endMinute);
      case ConditionType.PRESENCE:
        return cond.value > 0 ? '检测到有人在家' : '检测到无人在家';
      case ConditionType.SCENE_ACTIVE:
        return '场景 ' + RuleFormatter.sceneName(scenes, cond.targetId) + ' 被激活';
      default:
        return '未知条件';
    }
  }

  static actionText(action: RuleAction, devices: Device[], scenes: Scene[]): string {
    switch (action.type) {
      case ActionType.SET_POWER:
        return (action.value > 0 ? '开启 ' : '关闭 ') + RuleFormatter.deviceName(devices, action.deviceId);
      case ActionType.SET_BRIGHTNESS:
        return '把 ' + RuleFormatter.deviceName(devices, action.deviceId) + ' 亮度设为 ' +
          action.value.toString() + '%';
      case ActionType.SET_TEMPERATURE:
        return '把 ' + RuleFormatter.deviceName(devices, action.deviceId) + ' 设为 ' +
          action.value.toString() + '℃';
      case ActionType.SET_CURTAIN:
        return '把 ' + RuleFormatter.deviceName(devices, action.deviceId) + ' 开合度设为 ' +
          action.value.toString() + '%';
      case ActionType.EXECUTE_SCENE:
        return '执行场景 ' + RuleFormatter.sceneName(scenes, action.sceneId);
      case ActionType.DELAY_POWER_OFF:
        return '延迟 ' + action.delaySec.toString() + ' 秒关闭 ' +
          RuleFormatter.deviceName(devices, action.deviceId);
      default:
        return '未知动作';
    }
  }

  static conditionSummary(rule: AutomationRule, devices: Device[], scenes: Scene[]): string {
    if (rule.conditions.length === 0) {
      return '未设置条件';
    }
    const parts: string[] = [];
    for (let i = 0; i < rule.conditions.length; i++) {
      parts.push(RuleFormatter.conditionText(rule.conditions[i], devices, scenes));
    }
    const joiner = rule.conditions.length > 1 ? (rule.matchMode === MatchMode.ANY ? ' 或 ' : ' 且 ') : '';
    let text = '';
    for (let i = 0; i < parts.length; i++) {
      text = text + (i === 0 ? '' : joiner) + parts[i];
    }
    return text;
  }

  static actionSummary(rule: AutomationRule, devices: Device[], scenes: Scene[]): string {
    if (rule.actions.length === 0) {
      return '未设置动作';
    }
    const parts: string[] = [];
    for (let i = 0; i < rule.actions.length; i++) {
      parts.push(RuleFormatter.actionText(rule.actions[i], devices, scenes));
    }
    let text = '';
    for (let i = 0; i < parts.length; i++) {
      text = text + (i === 0 ? '' : '、') + parts[i];
    }
    return text;
  }
}
