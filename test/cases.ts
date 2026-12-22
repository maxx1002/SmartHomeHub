import { AutomationRule, CompareOp, ConditionType, MatchMode, PropertyKeys, RuleCondition } from './RuleModels';
import { EngineContext, RuleEngine } from './RuleEngine';
import { Device, DeviceType } from './DeviceModels';
import { SensorState } from './SensorModels';

/* ---------- 测试脚手架 ---------- */

function mkDevices(): Device[] {
  const ac = new Device('dev_ac_living', '客厅空调', DeviceType.AC, 'living');
  const light = new Device('dev_light_study', '书房台灯', DeviceType.LIGHT, 'study');
  const hum = new Device('dev_humidifier_bedroom', '主卧加湿器', DeviceType.HUMIDIFIER, 'bedroom');
  ac.targetTemp = 26;
  light.brightness = 60;
  hum.power = false;
  return [ac, light, hum];
}

function mkSensor(): SensorState {
  const s = new SensorState();
  s.temperature = 26.0;
  s.humidity = 52;
  s.lux = 260;
  s.pm25 = 38;
  s.presence = true;
  return s;
}

function at(hour: number, minute: number): number {
  return new Date(2026, 11, 22, hour, minute, 0, 0).getTime();
}

interface CaseResult { id: string; name: string; mock: string; expect: boolean; actual: boolean; }

const results: CaseResult[] = [];

function run(id: string, name: string, mock: string, expect: boolean, fn: () => boolean): void {
  let actual = false;
  let err = '';
  try {
    actual = fn();
  } catch (e) {
    err = (e as Error).message;
  }
  results.push({ id, name, mock, expect, actual });
  const pass = actual === expect && err === '';
  console.log(`[${pass ? 'PASS' : 'FAIL'}] ${id} ${name} | mock=${mock} | expect=${expect} | actual=${actual}${err ? ' | error=' + err : ''}`);
}

/* ---------- 用例 ---------- */

// T1 正常：温度高于阈值命中
run('T1', '高温自动制冷-命中', 'temperature=29.0, condition GT 28', true, () => {
  const rule = new AutomationRule('高温自动制冷');
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.TEMPERATURE, CompareOp.GT, 28));
  const sensor = mkSensor();
  sensor.temperature = 29.0;
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), sensor, [], at(12, 0)));
});

// T2 正常：温度低于阈值不命中
run('T2', '高温自动制冷-不命中', 'temperature=27.5, condition GT 28', false, () => {
  const rule = new AutomationRule('高温自动制冷');
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.TEMPERATURE, CompareOp.GT, 28));
  const sensor = mkSensor();
  sensor.temperature = 27.5;
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), sensor, [], at(12, 0)));
});

// T3 边界：等于阈值，GT 应判 false
run('T3', '阈值等值边界', 'temperature=28.0, condition GT 28', false, () => {
  const sensor = mkSensor();
  sensor.temperature = 28.0;
  return RuleEngine.compare(sensor.temperature, CompareOp.GT, 28);
});

// T4 边界：略高于阈值
run('T4', '阈值临界上浮', 'temperature=28.01, condition GT 28', true, () => {
  const sensor = mkSensor();
  sensor.temperature = 28.01;
  return RuleEngine.compare(sensor.temperature, CompareOp.GT, 28);
});

// T5 边界：PM2.5 恰为 75，GT 75 应 false
run('T5', 'PM2.5 阈值等值', 'pm25=75, condition GT 75', false, () => {
  const sensor = mkSensor();
  sensor.pm25 = 75;
  return RuleEngine.compare(sensor.pm25, CompareOp.GT, 75);
});

// T6 边界：PM2.5 越界
run('T6', 'PM2.5 阈值越界', 'pm25=75.1, condition GT 75', true, () => {
  const sensor = mkSensor();
  sensor.pm25 = 75.1;
  return RuleEngine.compare(sensor.pm25, CompareOp.GT, 75);
});

// T7 正常：湿度偏低命中加湿
run('T7', '干燥自动加湿-命中', 'humidity=30, condition LT 35', true, () => {
  const rule = new AutomationRule('干燥自动加湿');
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.HUMIDITY, CompareOp.LT, 35));
  const sensor = mkSensor();
  sensor.humidity = 30;
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), sensor, [], at(12, 0)));
});

// T8 边界：时间段起点 01:00
run('T8', '时间段下边界', 'now=01:00, range 01:00-05:00', true, () => {
  const rule = new AutomationRule('夜间起夜柔光');
  rule.conditions.push(RuleCondition.timeRange(60, 300));
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(1, 0)));
});

// T9 边界：时间段终点 05:00
run('T9', '时间段上边界', 'now=05:00, range 01:00-05:00', true, () => {
  const rule = new AutomationRule('夜间起夜柔光');
  rule.conditions.push(RuleCondition.timeRange(60, 300));
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(5, 0)));
});

// T10 边界：时间段外 05:01
run('T10', '时间段越界', 'now=05:01, range 01:00-05:00', false, () => {
  const rule = new AutomationRule('夜间起夜柔光');
  rule.conditions.push(RuleCondition.timeRange(60, 300));
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(5, 1)));
});

// T11 边界：跨零点区间 23:30
run('T11', '跨零点区间-深夜命中', 'now=23:30, range 22:00-06:00', true, () => {
  const rule = new AutomationRule('跨零点');
  rule.conditions.push(RuleCondition.timeRange(1320, 360));
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(23, 30)));
});

// T12 边界：跨零点区间 03:00
run('T12', '跨零点区间-凌晨命中', 'now=03:00, range 22:00-06:00', true, () => {
  const rule = new AutomationRule('跨零点');
  rule.conditions.push(RuleCondition.timeRange(1320, 360));
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(3, 0)));
});

// T13 边界：跨零点区间外 12:00
run('T13', '跨零点区间-白天不命中', 'now=12:00, range 22:00-06:00', false, () => {
  const rule = new AutomationRule('跨零点');
  rule.conditions.push(RuleCondition.timeRange(1320, 360));
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(12, 0)));
});

// T14 正常：ANY 模式命中其一
run('T14', 'ANY 任一满足', 'temp=29(hit)+hum=52(miss), matchMode=ANY', true, () => {
  const rule = new AutomationRule('任一满足');
  rule.matchMode = MatchMode.ANY;
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.TEMPERATURE, CompareOp.GT, 28));
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.HUMIDITY, CompareOp.LT, 35));
  const sensor = mkSensor();
  sensor.temperature = 29;
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), sensor, [], at(12, 0)));
});

// T15 边界：ALL 模式少一条不满足
run('T15', 'ALL 全部满足-部分不满足', 'temp=29(hit)+hum=52(miss), matchMode=ALL', false, () => {
  const rule = new AutomationRule('全部满足');
  rule.matchMode = MatchMode.ALL;
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.TEMPERATURE, CompareOp.GT, 28));
  rule.conditions.push(RuleCondition.sensor(PropertyKeys.HUMIDITY, CompareOp.LT, 35));
  const sensor = mkSensor();
  sensor.temperature = 29;
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), sensor, [], at(12, 0)));
});

// T16 异常：目标设备不存在
run('T16', '目标设备缺失', 'deviceId=dev_not_exist', false, () => {
  const cond = RuleCondition.powerOn('dev_not_exist');
  return RuleEngine.check(cond, new EngineContext(mkDevices(), mkSensor(), [], at(12, 0)));
});

// T17 异常：规则无任何条件
run('T17', '空条件规则', 'conditions=[]', false, () => {
  const rule = new AutomationRule('空规则');
  return RuleEngine.evaluate(rule, new EngineContext(mkDevices(), mkSensor(), [], at(12, 0)));
});

// T18 正常：场景激活判定
run('T18', '场景激活判定', 'activeSceneIds=[scene_movie], cond target=scene_movie', true, () => {
  const cond = new RuleCondition(ConditionType.SCENE_ACTIVE);
  cond.targetId = 'scene_movie';
  return RuleEngine.check(cond, new EngineContext(mkDevices(), mkSensor(), ['scene_movie'], at(21, 0)));
});

// T19 异常：冷却期内不重复触发
run('T19', '冷却时间约束', 'cooldown=300s, firedAt=now-120s', false, () => {
  const rule = new AutomationRule('冷却校验');
  rule.cooldownSec = 300;
  const now = at(12, 0);
  rule.markFired(now - 120 * 1000);
  return rule.canFire(now);
});

// T20 边界：EQ 浮点容差
run('T20', '浮点等值容差', 'left=26.0000004, op=EQ, right=26', true, () => {
  return RuleEngine.compare(26.0000004, CompareOp.EQ, 26);
});

// T21 边界：人体存在条件
run('T21', '人在家判定', 'presence=true, cond value=1', true, () => {
  const cond = new RuleCondition(ConditionType.PRESENCE);
  cond.value = 1;
  return RuleEngine.check(cond, new EngineContext(mkDevices(), mkSensor(), [], at(3, 0)));
});

// T22 边界：设备属性条件（GE）
run('T22', '设备属性等值下限', 'targetTemp=24, condition GE 24', true, () => {
  const cond = new RuleCondition(ConditionType.DEVICE_VALUE);
  cond.targetId = 'dev_ac_living';
  cond.property = PropertyKeys.TARGET_TEMP;
  cond.op = CompareOp.GE;
  cond.value = 24;
  const devices = mkDevices();
  devices[0].targetTemp = 24;
  return RuleEngine.check(cond, new EngineContext(devices, mkSensor(), [], at(12, 0)));
});

/* ---------- 汇总 ---------- */

const total = results.length;
const passed = results.filter(r => r.expect === r.actual).length;
console.log('');
console.log(`TOTAL=${total} PASSED=${passed} FAILED=${total - passed}`);
