import { IdGen } from '../common/IdGen';

/**
 * 条件类型
 */
export enum ConditionType {
  DEVICE_POWER = 'DEVICE_POWER',
  DEVICE_VALUE = 'DEVICE_VALUE',
  SENSOR_RANGE = 'SENSOR_RANGE',
  TIME_RANGE = 'TIME_RANGE',
  PRESENCE = 'PRESENCE',
  SCENE_ACTIVE = 'SCENE_ACTIVE'
}

/**
 * 比较运算符
 */
export enum CompareOp {
  GT = 'GT',
  GE = 'GE',
  LT = 'LT',
  LE = 'LE',
  EQ = 'EQ'
}

/**
 * 动作类型
 */
export enum ActionType {
  SET_POWER = 'SET_POWER',
  SET_BRIGHTNESS = 'SET_BRIGHTNESS',
  SET_TEMPERATURE = 'SET_TEMPERATURE',
  SET_CURTAIN = 'SET_CURTAIN',
  EXECUTE_SCENE = 'EXECUTE_SCENE',
  DELAY_POWER_OFF = 'DELAY_POWER_OFF'
}

/**
 * 多条件匹配方式
 */
export enum MatchMode {
  ALL = 'ALL',
  ANY = 'ANY'
}

/**
 * 传感器/设备属性键
 */
export class PropertyKeys {
  static readonly TEMPERATURE: string = 'temperature';
  static readonly HUMIDITY: string = 'humidity';
  static readonly LUX: string = 'lux';
  static readonly PM25: string = 'pm25';
  static readonly BRIGHTNESS: string = 'brightness';
  static readonly TARGET_TEMP: string = 'targetTemp';
  static readonly OPEN_PERCENT: string = 'openPercent';

  static sensorKeys(): string[] {
    return [PropertyKeys.TEMPERATURE, PropertyKeys.HUMIDITY, PropertyKeys.LUX, PropertyKeys.PM25];
  }

  static sensorLabel(key: string): string {
    switch (key) {
      case PropertyKeys.TEMPERATURE:
        return '温度';
      case PropertyKeys.HUMIDITY:
        return '湿度';
      case PropertyKeys.LUX:
        return '光照';
      case PropertyKeys.PM25:
        return 'PM2.5';
      case PropertyKeys.BRIGHTNESS:
        return '亮度';
      case PropertyKeys.TARGET_TEMP:
        return '目标温度';
      case PropertyKeys.OPEN_PERCENT:
        return '开合度';
      default:
        return key;
    }
  }

  static sensorUnit(key: string): string {
    switch (key) {
      case PropertyKeys.TEMPERATURE:
      case PropertyKeys.TARGET_TEMP:
        return '℃';
      case PropertyKeys.HUMIDITY:
        return '%';
      case PropertyKeys.LUX:
        return 'lx';
      case PropertyKeys.PM25:
        return 'μg/m³';
      default:
        return '%';
    }
  }

  static sensorMin(key: string): number {
    switch (key) {
      case PropertyKeys.TEMPERATURE:
        return 10;
      case PropertyKeys.HUMIDITY:
        return 20;
      case PropertyKeys.LUX:
        return 0;
      case PropertyKeys.PM25:
        return 0;
      default:
        return 0;
    }
  }

  static sensorMax(key: string): number {
    switch (key) {
      case PropertyKeys.TEMPERATURE:
        return 38;
      case PropertyKeys.HUMIDITY:
        return 90;
      case PropertyKeys.LUX:
        return 2000;
      case PropertyKeys.PM25:
        return 200;
      default:
        return 100;
    }
  }
}

export interface ConditionDto {
  id: string;
  type: string;
  targetId: string;
  property: string;
  op: string;
  value: number;
  startMinute: number;
  endMinute: number;
}

/**
 * 规则条件：描述"什么情况下"
 */
export class RuleCondition {
  id: string;
  type: ConditionType;
  targetId: string;
  property: string;
  op: CompareOp;
  value: number;
  startMinute: number;
  endMinute: number;

  constructor(type: ConditionType) {
    this.id = IdGen.next('cond');
    this.type = type;
    this.targetId = '';
    this.property = '';
    this.op = CompareOp.GT;
    this.value = 0;
    this.startMinute = 0;
    this.endMinute = 0;
  }

  toDto(): ConditionDto {
    const dto: ConditionDto = {
      id: this.id,
      type: this.type.toString(),
      targetId: this.targetId,
      property: this.property,
      op: this.op.toString(),
      value: this.value,
      startMinute: this.startMinute,
      endMinute: this.endMinute
    };
    return dto;
  }

  static fromDto(dto: ConditionDto): RuleCondition {
    const cond = new RuleCondition(dto.type as ConditionType);
    cond.id = dto.id;
    cond.targetId = dto.targetId;
    cond.property = dto.property;
    cond.op = dto.op as CompareOp;
    cond.value = dto.value;
    cond.startMinute = dto.startMinute;
    cond.endMinute = dto.endMinute;
    return cond;
  }

  static powerOn(deviceId: string): RuleCondition {
    const cond = new RuleCondition(ConditionType.DEVICE_POWER);
    cond.targetId = deviceId;
    cond.op = CompareOp.EQ;
    cond.value = 1;
    return cond;
  }

  static sensor(kind: string, op: CompareOp, value: number): RuleCondition {
    const cond = new RuleCondition(ConditionType.SENSOR_RANGE);
    cond.property = kind;
    cond.op = op;
    cond.value = value;
    return cond;
  }

  static timeRange(startMinute: number, endMinute: number): RuleCondition {
    const cond = new RuleCondition(ConditionType.TIME_RANGE);
    cond.startMinute = startMinute;
    cond.endMinute = endMinute;
    return cond;
  }
}

export interface ActionDto {
  id: string;
  type: string;
  deviceId: string;
  sceneId: string;
  value: number;
  delaySec: number;
}

/**
 * 规则动作：描述"做什么"
 */
export class RuleAction {
  id: string;
  type: ActionType;
  deviceId: string;
  sceneId: string;
  value: number;
  delaySec: number;

  constructor(type: ActionType) {
    this.id = IdGen.next('act');
    this.type = type;
    this.deviceId = '';
    this.sceneId = '';
    this.value = 0;
    this.delaySec = 0;
  }

  toDto(): ActionDto {
    const dto: ActionDto = {
      id: this.id,
      type: this.type.toString(),
      deviceId: this.deviceId,
      sceneId: this.sceneId,
      value: this.value,
      delaySec: this.delaySec
    };
    return dto;
  }

  static fromDto(dto: ActionDto): RuleAction {
    const action = new RuleAction(dto.type as ActionType);
    action.id = dto.id;
    action.deviceId = dto.deviceId;
    action.sceneId = dto.sceneId;
    action.value = dto.value;
    action.delaySec = dto.delaySec;
    return action;
  }

  static power(deviceId: string, on: boolean): RuleAction {
    const action = new RuleAction(ActionType.SET_POWER);
    action.deviceId = deviceId;
    action.value = on ? 1 : 0;
    return action;
  }

  static brightness(deviceId: string, percent: number): RuleAction {
    const action = new RuleAction(ActionType.SET_BRIGHTNESS);
    action.deviceId = deviceId;
    action.value = percent;
    return action;
  }

  static temperature(deviceId: string, temp: number): RuleAction {
    const action = new RuleAction(ActionType.SET_TEMPERATURE);
    action.deviceId = deviceId;
    action.value = temp;
    return action;
  }

  static curtain(deviceId: string, percent: number): RuleAction {
    const action = new RuleAction(ActionType.SET_CURTAIN);
    action.deviceId = deviceId;
    action.value = percent;
    return action;
  }

  static scene(sceneId: string): RuleAction {
    const action = new RuleAction(ActionType.EXECUTE_SCENE);
    action.sceneId = sceneId;
    return action;
  }

  static delayOff(deviceId: string, delaySec: number): RuleAction {
    const action = new RuleAction(ActionType.DELAY_POWER_OFF);
    action.deviceId = deviceId;
    action.delaySec = delaySec;
    return action;
  }
}

export interface RuleDto {
  id: string;
  name: string;
  enabled: boolean;
  matchMode: string;
  priority: number;
  cooldownSec: number;
  conditions: ConditionDto[];
  actions: ActionDto[];
  triggerCount: number;
  lastTriggeredAt: number;
  createdAt: number;
  builtin: boolean;
}

/**
 * 自动化规则实体
 */
export class AutomationRule {
  id: string;
  name: string;
  enabled: boolean = true;
  matchMode: MatchMode = MatchMode.ALL;
  priority: number = 5;
  cooldownSec: number = 120;
  conditions: RuleCondition[] = [];
  actions: RuleAction[] = [];
  triggerCount: number = 0;
  lastTriggeredAt: number = 0;
  createdAt: number = 0;
  builtin: boolean = false;

  constructor(name: string) {
    this.id = IdGen.next('rule');
    this.name = name;
    this.createdAt = Date.now();
  }

  get conditionCount(): number {
    return this.conditions.length;
  }

  get actionCount(): number {
    return this.actions.length;
  }

  canFire(now: number): boolean {
    if (!this.enabled) {
      return false;
    }
    if (this.lastTriggeredAt <= 0) {
      return true;
    }
    return (now - this.lastTriggeredAt) >= this.cooldownSec * 1000;
  }

  markFired(now: number): void {
    this.lastTriggeredAt = now;
    this.triggerCount = this.triggerCount + 1;
  }

  toDto(): RuleDto {
    const conditions: ConditionDto[] = [];
    for (let i = 0; i < this.conditions.length; i++) {
      conditions.push(this.conditions[i].toDto());
    }
    const actions: ActionDto[] = [];
    for (let i = 0; i < this.actions.length; i++) {
      actions.push(this.actions[i].toDto());
    }
    const dto: RuleDto = {
      id: this.id,
      name: this.name,
      enabled: this.enabled,
      matchMode: this.matchMode.toString(),
      priority: this.priority,
      cooldownSec: this.cooldownSec,
      conditions: conditions,
      actions: actions,
      triggerCount: this.triggerCount,
      lastTriggeredAt: this.lastTriggeredAt,
      createdAt: this.createdAt,
      builtin: this.builtin
    };
    return dto;
  }

  static fromDto(dto: RuleDto): AutomationRule {
    const rule = new AutomationRule(dto.name);
    rule.id = dto.id;
    rule.enabled = dto.enabled;
    rule.matchMode = dto.matchMode as MatchMode;
    rule.priority = dto.priority;
    rule.cooldownSec = dto.cooldownSec;
    rule.triggerCount = dto.triggerCount;
    rule.lastTriggeredAt = dto.lastTriggeredAt;
    rule.createdAt = dto.createdAt;
    rule.builtin = dto.builtin;
    for (let i = 0; i < dto.conditions.length; i++) {
      rule.conditions.push(RuleCondition.fromDto(dto.conditions[i]));
    }
    for (let i = 0; i < dto.actions.length; i++) {
      rule.actions.push(RuleAction.fromDto(dto.actions[i]));
    }
    return rule;
  }
}
