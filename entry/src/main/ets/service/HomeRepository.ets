import { common } from '@kit.AbilityKit';
import { AppConstants } from '../common/AppConstants';
import { AppTheme } from '../common/AppTheme';
import { IdGen } from '../common/IdGen';
import { Device, DeviceDto, DeviceType } from '../model/DeviceModels';
import { LogDto, LogEntry, LogLevel } from '../model/LogModels';
import { Scene, SceneDto } from '../model/SceneModels';
import { SensorDto, SensorState } from '../model/SensorModels';
import { HomeSettings, SettingsDto } from '../model/SettingsModels';
import {
  ActionType,
  AutomationRule,
  CompareOp,
  ConditionType,
  MatchMode,
  PropertyKeys,
  RuleAction,
  RuleCondition,
  RuleDto
} from '../model/RuleModels';
import { StorageService } from './StorageService';
import { EngineContext, RuleEngine } from './RuleEngine';

/**
 * 整份应用状态的序列化结构
 */
export interface HomeStateDto {
  version: number;
  devices: DeviceDto[];
  rules: RuleDto[];
  scenes: SceneDto[];
  logs: LogDto[];
  sensor: SensorDto;
  settings: SettingsDto;
  activeSceneIds: string[];
}

/**
 * 家庭数据仓库（单例）
 * 职责：设备/场景/规则/日志的增删改查、规则求值与执行、持久化、UI 刷新通知
 */
export class HomeRepository {
  private static sInstance: HomeRepository | null = null;

  static get instance(): HomeRepository {
    let inst = HomeRepository.sInstance;
    if (inst === null) {
      inst = new HomeRepository();
      HomeRepository.sInstance = inst;
    }
    return inst;
  }

  devices: Device[] = [];
  rules: AutomationRule[] = [];
  scenes: Scene[] = [];
  logs: LogEntry[] = [];
  sensor: SensorState = new SensorState();
  settings: HomeSettings = new HomeSettings();
  activeSceneIds: string[] = [];
  revision: number = 0;
  loaded: boolean = false;

  private storage: StorageService = new StorageService();
  private saveTimer: number = -1;

  // ------------------------------------------------------------------ 生命周期

  async init(context: common.Context): Promise<void> {
    await this.storage.init(context);
    const raw = await this.storage.read();
    if (raw.length === 0) {
      this.seedDefaults();
      await this.persistNow();
    } else {
      try {
        this.restore(raw);
      } catch (error) {
        this.seedDefaults();
        await this.persistNow();
      }
    }
    this.sensor.updatedAt = Date.now();
    this.loaded = true;
    this.addLog(LogLevel.SYSTEM, '应用启动', '本地数据加载完成，共 ' + this.devices.length.toString() + ' 台设备');
    this.bump();
  }

  private seedDefaults(): void {
    this.devices = this.buildDevices();
    this.scenes = this.buildScenes();
    this.rules = this.buildRules();
    this.logs = [];
    this.activeSceneIds = ['scene_home'];
    this.settings = new HomeSettings();
    this.sensor = new SensorState();
    this.sensor.temperature = 26.4;
    this.sensor.humidity = 48.0;
    this.sensor.lux = 240;
    this.sensor.pm25 = 32;
    this.sensor.presence = true;
    this.sensor.updatedAt = Date.now();
    this.addLog(LogLevel.SYSTEM, '初始化', '已生成默认家庭模板：3 个房间、12 台可控设备 + 1 个环境传感器');
    this.addLog(LogLevel.SCENE, '回家模式', '默认场景已激活');
  }

  // ------------------------------------------------------------------ 默认数据

  private buildDevices(): Device[] {
    const list: Device[] = [];

    const livingLight = new Device('dev_light_living', '客厅主灯', DeviceType.LIGHT, 'living');
    livingLight.power = true;
    livingLight.brightness = 70;
    livingLight.colorTemp = 4200;
    livingLight.todayKwh = 0.46;
    livingLight.totalMinutes = 1860;
    livingLight.updatedAt = Date.now();
    list.push(livingLight);

    const ambient = new Device('dev_light_ambient', '氛围灯带', DeviceType.LIGHT, 'living');
    ambient.power = true;
    ambient.brightness = 35;
    ambient.colorTemp = 3000;
    ambient.todayKwh = 0.12;
    ambient.totalMinutes = 640;
    ambient.updatedAt = Date.now();
    list.push(ambient);

    const ac = new Device('dev_ac_living', '客厅空调', DeviceType.AC, 'living');
    ac.power = true;
    ac.targetTemp = 26;
    ac.fanLevel = 2;
    ac.todayKwh = 2.35;
    ac.totalMinutes = 320;
    ac.updatedAt = Date.now();
    list.push(ac);

    const curtain = new Device('dev_curtain_living', '客厅窗帘', DeviceType.CURTAIN, 'living');
    curtain.power = true;
    curtain.openPercent = 65;
    curtain.todayKwh = 0.02;
    curtain.totalMinutes = 95;
    curtain.updatedAt = Date.now();
    list.push(curtain);

    const tvSocket = new Device('dev_socket_tv', '影音插座', DeviceType.SOCKET, 'living');
    tvSocket.power = true;
    tvSocket.todayKwh = 0.58;
    tvSocket.totalMinutes = 210;
    tvSocket.updatedAt = Date.now();
    list.push(tvSocket);

    const bedroomLight = new Device('dev_light_bedroom', '主卧吸顶灯', DeviceType.LIGHT, 'bedroom');
    bedroomLight.power = false;
    bedroomLight.brightness = 55;
    bedroomLight.colorTemp = 3500;
    bedroomLight.todayKwh = 0.18;
    bedroomLight.totalMinutes = 420;
    bedroomLight.updatedAt = Date.now();
    list.push(bedroomLight);

    const humidifier = new Device('dev_humidifier_bedroom', '主卧加湿器', DeviceType.HUMIDIFIER, 'bedroom');
    humidifier.power = false;
    humidifier.todayKwh = 0.09;
    humidifier.totalMinutes = 120;
    humidifier.updatedAt = Date.now();
    list.push(humidifier);

    const lock = new Device('dev_lock_door', '智能门锁', DeviceType.LOCK, 'bedroom');
    lock.power = true;
    lock.todayKwh = 0.01;
    lock.totalMinutes = 1440;
    lock.updatedAt = Date.now();
    list.push(lock);

    const studyLight = new Device('dev_light_study', '书房台灯', DeviceType.LIGHT, 'study');
    studyLight.power = false;
    studyLight.brightness = 45;
    studyLight.colorTemp = 5000;
    studyLight.todayKwh = 0.07;
    studyLight.totalMinutes = 260;
    studyLight.updatedAt = Date.now();
    list.push(studyLight);

    const purifier = new Device('dev_purifier_study', '书房净化器', DeviceType.PURIFIER, 'study');
    purifier.power = true;
    purifier.fanLevel = 2;
    purifier.todayKwh = 0.31;
    purifier.totalMinutes = 480;
    purifier.updatedAt = Date.now();
    list.push(purifier);

    const kitchenSocket = new Device('dev_socket_kitchen', '厨房插座', DeviceType.SOCKET, 'kitchen');
    kitchenSocket.power = false;
    kitchenSocket.todayKwh = 0.64;
    kitchenSocket.totalMinutes = 85;
    kitchenSocket.updatedAt = Date.now();
    list.push(kitchenSocket);

    const balconyFan = new Device('dev_fan_balcony', '阳台换气扇', DeviceType.FAN, 'balcony');
    balconyFan.power = false;
    balconyFan.fanLevel = 1;
    balconyFan.todayKwh = 0.05;
    balconyFan.totalMinutes = 60;
    balconyFan.updatedAt = Date.now();
    list.push(balconyFan);

    const sensorDevice = new Device('dev_sensor_env', '环境传感器', DeviceType.SENSOR, 'living');
    sensorDevice.power = true;
    sensorDevice.todayKwh = 0.01;
    sensorDevice.totalMinutes = 1440;
    sensorDevice.updatedAt = Date.now();
    list.push(sensorDevice);

    return list;
  }

  private buildScenes(): Scene[] {
    const list: Scene[] = [];

    const home = new Scene('回家模式', '🏠', AppTheme.ACCENT);
    home.id = 'scene_home';
    home.preset = true;
    home.actions.push(RuleAction.power('dev_light_living', true));
    home.actions.push(RuleAction.brightness('dev_light_living', 75));
    home.actions.push(RuleAction.brightness('dev_light_ambient', 40));
    home.actions.push(RuleAction.power('dev_ac_living', true));
    home.actions.push(RuleAction.temperature('dev_ac_living', 26));
    home.actions.push(RuleAction.curtain('dev_curtain_living', 70));
    list.push(home);

    const away = new Scene('离家模式', '🚪', AppTheme.BLUE);
    away.id = 'scene_away';
    away.preset = true;
    away.actions.push(RuleAction.power('dev_light_living', false));
    away.actions.push(RuleAction.power('dev_light_ambient', false));
    away.actions.push(RuleAction.power('dev_socket_tv', false));
    away.actions.push(RuleAction.power('dev_ac_living', false));
    away.actions.push(RuleAction.curtain('dev_curtain_living', 0));
    away.actions.push(RuleAction.delayOff('dev_ac_living', 60));
    list.push(away);

    const movie = new Scene('观影模式', '🎬', AppTheme.PURPLE);
    movie.id = 'scene_movie';
    movie.preset = true;
    movie.actions.push(RuleAction.power('dev_light_living', true));
    movie.actions.push(RuleAction.brightness('dev_light_living', 8));
    movie.actions.push(RuleAction.curtain('dev_curtain_living', 0));
    movie.actions.push(RuleAction.power('dev_socket_tv', true));
    movie.actions.push(RuleAction.temperature('dev_ac_living', 25));
    list.push(movie);

    const sleep = new Scene('睡眠模式', '🌙', AppTheme.AMBER);
    sleep.id = 'scene_sleep';
    sleep.preset = true;
    sleep.actions.push(RuleAction.power('dev_light_living', false));
    sleep.actions.push(RuleAction.power('dev_light_ambient', false));
    sleep.actions.push(RuleAction.power('dev_light_bedroom', false));
    sleep.actions.push(RuleAction.power('dev_socket_tv', false));
    sleep.actions.push(RuleAction.curtain('dev_curtain_living', 0));
    sleep.actions.push(RuleAction.power('dev_humidifier_bedroom', true));
    sleep.actions.push(RuleAction.temperature('dev_ac_living', 27));
    list.push(sleep);

    return list;
  }

  private buildRules(): AutomationRule[] {
    const list: AutomationRule[] = [];

    const hot = new AutomationRule('高温自动制冷');
    hot.id = 'rule_hot_ac';
    hot.priority = 6;
    hot.cooldownSec = 300;
    hot.builtin = true;
    hot.conditions.push(RuleCondition.sensor(PropertyKeys.TEMPERATURE, CompareOp.GT, 28));
    hot.actions.push(RuleAction.power('dev_ac_living', true));
    hot.actions.push(RuleAction.temperature('dev_ac_living', 24));
    list.push(hot);

    const dry = new AutomationRule('干燥自动加湿');
    dry.id = 'rule_dry_humidifier';
    dry.priority = 5;
    dry.cooldownSec = 300;
    dry.builtin = true;
    dry.conditions.push(RuleCondition.sensor(PropertyKeys.HUMIDITY, CompareOp.LT, 35));
    dry.actions.push(RuleAction.power('dev_humidifier_bedroom', true));
    list.push(dry);

    const night = new AutomationRule('夜间起夜柔光');
    night.id = 'rule_night_light';
    night.priority = 8;
    night.cooldownSec = 600;
    night.builtin = true;
    night.matchMode = MatchMode.ALL;
    night.conditions.push(RuleCondition.timeRange(60, 300));
    const nightPresence = new RuleCondition(ConditionType.PRESENCE);
    nightPresence.value = 1;
    night.conditions.push(nightPresence);
    night.actions.push(RuleAction.power('dev_light_study', true));
    night.actions.push(RuleAction.brightness('dev_light_study', 12));
    list.push(night);

    const away = new AutomationRule('离家自动断电');
    away.id = 'rule_away_off';
    away.priority = 9;
    away.cooldownSec = 60;
    away.builtin = true;
    const awayCond = new RuleCondition(ConditionType.SCENE_ACTIVE);
    awayCond.targetId = 'scene_away';
    away.conditions.push(awayCond);
    away.actions.push(RuleAction.power('dev_light_living', false));
    away.actions.push(RuleAction.power('dev_light_ambient', false));
    away.actions.push(RuleAction.power('dev_socket_kitchen', false));
    away.actions.push(RuleAction.power('dev_fan_balcony', false));
    list.push(away);

    const dark = new AutomationRule('傍晚自动补光');
    dark.id = 'rule_dark_lamp';
    dark.priority = 4;
    dark.cooldownSec = 120;
    dark.builtin = true;
    dark.matchMode = MatchMode.ALL;
    dark.conditions.push(RuleCondition.sensor(PropertyKeys.LUX, CompareOp.LT, 40));
    dark.conditions.push(RuleCondition.timeRange(1080, 1380));
    dark.actions.push(RuleAction.power('dev_light_ambient', true));
    dark.actions.push(RuleAction.brightness('dev_light_ambient', 45));
    list.push(dark);

    const movie = new AutomationRule('观影氛围联动');
    movie.id = 'rule_movie_dim';
    movie.priority = 7;
    movie.cooldownSec = 60;
    movie.builtin = true;
    const movieCond = new RuleCondition(ConditionType.SCENE_ACTIVE);
    movieCond.targetId = 'scene_movie';
    movie.conditions.push(movieCond);
    movie.actions.push(RuleAction.brightness('dev_light_living', 8));
    movie.actions.push(RuleAction.curtain('dev_curtain_living', 0));
    movie.actions.push(RuleAction.temperature('dev_ac_living', 25));
    list.push(movie);

    const purify = new AutomationRule('空气变差自动净化');
    purify.id = 'rule_air_purify';
    purify.priority = 5;
    purify.cooldownSec = 600;
    purify.builtin = true;
    purify.conditions.push(RuleCondition.sensor(PropertyKeys.PM25, CompareOp.GT, 75));
    purify.actions.push(RuleAction.power('dev_purifier_study', true));
    list.push(purify);

    const welcome = new AutomationRule('回家自动迎宾');
    welcome.id = 'rule_home_welcome';
    welcome.priority = 7;
    welcome.cooldownSec = 60;
    welcome.builtin = true;
    const welcomeCond = new RuleCondition(ConditionType.SCENE_ACTIVE);
    welcomeCond.targetId = 'scene_home';
    welcome.conditions.push(welcomeCond);
    welcome.actions.push(RuleAction.brightness('dev_light_living', 85));
    welcome.actions.push(RuleAction.temperature('dev_ac_living', 26));
    welcome.actions.push(RuleAction.power('dev_socket_tv', false));
    list.push(welcome);

    return list;
  }

  // ------------------------------------------------------------------ 序列化

  serialize(): string {
    const deviceDtos: DeviceDto[] = [];
    for (let i = 0; i < this.devices.length; i++) {
      deviceDtos.push(this.devices[i].toDto());
    }
    const ruleDtos: RuleDto[] = [];
    for (let i = 0; i < this.rules.length; i++) {
      ruleDtos.push(this.rules[i].toDto());
    }
    const sceneDtos: SceneDto[] = [];
    for (let i = 0; i < this.scenes.length; i++) {
      sceneDtos.push(this.scenes[i].toDto());
    }
    const logDtos: LogDto[] = [];
    for (let i = 0; i < this.logs.length; i++) {
      logDtos.push(this.logs[i].toDto());
    }
    const dto: HomeStateDto = {
      version: AppConstants.STATE_VERSION,
      devices: deviceDtos,
      rules: ruleDtos,
      scenes: sceneDtos,
      logs: logDtos,
      sensor: this.sensor.toDto(),
      settings: this.settings.toDto(),
      activeSceneIds: this.activeSceneIds
    };
    return JSON.stringify(dto);
  }

  private restore(json: string): void {
    const dto = JSON.parse(json) as HomeStateDto;
    this.devices = [];
    for (let i = 0; i < dto.devices.length; i++) {
      this.devices.push(Device.fromDto(dto.devices[i]));
    }
    this.rules = [];
    for (let i = 0; i < dto.rules.length; i++) {
      this.rules.push(AutomationRule.fromDto(dto.rules[i]));
    }
    this.scenes = [];
    for (let i = 0; i < dto.scenes.length; i++) {
      this.scenes.push(Scene.fromDto(dto.scenes[i]));
    }
    this.logs = [];
    for (let i = 0; i < dto.logs.length; i++) {
      this.logs.push(LogEntry.fromDto(dto.logs[i]));
    }
    this.sensor = SensorState.fromDto(dto.sensor);
    this.settings = HomeSettings.fromDto(dto.settings);
    this.activeSceneIds = dto.activeSceneIds;
  }

  async persistNow(): Promise<void> {
    await this.storage.write(this.serialize());
  }

  schedulePersist(): void {
    if (this.saveTimer !== -1) {
      clearTimeout(this.saveTimer);
    }
    this.saveTimer = setTimeout(() => {
      this.saveTimer = -1;
      this.persistNow();
    }, AppConstants.PERSIST_DELAY);
  }

  bump(): void {
    this.revision = this.revision + 1;
    AppStorage.setOrCreate(AppConstants.REVISION_KEY, this.revision);
  }

  // ------------------------------------------------------------------ 查询

  findDevice(id: string): Device | undefined {
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].id === id) {
        return this.devices[i];
      }
    }
    return undefined;
  }

  findScene(id: string): Scene | undefined {
    for (let i = 0; i < this.scenes.length; i++) {
      if (this.scenes[i].id === id) {
        return this.scenes[i];
      }
    }
    return undefined;
  }

  findRule(id: string): AutomationRule | undefined {
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].id === id) {
        return this.rules[i];
      }
    }
    return undefined;
  }

  devicesOfRoom(roomId: string): Device[] {
    if (roomId === 'all') {
      return this.devices;
    }
    return this.devices.filter((item: Device) => item.roomId === roomId);
  }

  get onlineCount(): number {
    let count = 0;
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].online) {
        count = count + 1;
      }
    }
    return count;
  }

  get activeCount(): number {
    let count = 0;
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].power && this.devices[i].type !== DeviceType.SENSOR) {
        count = count + 1;
      }
    }
    return count;
  }

  get totalEnergy(): number {
    let total = 0;
    for (let i = 0; i < this.devices.length; i++) {
      total = total + this.devices[i].todayKwh;
    }
    return total;
  }

  get enabledRuleCount(): number {
    let count = 0;
    for (let i = 0; i < this.rules.length; i++) {
      if (this.rules[i].enabled) {
        count = count + 1;
      }
    }
    return count;
  }

  get ruleTriggerTotal(): number {
    let total = 0;
    for (let i = 0; i < this.rules.length; i++) {
      total = total + this.rules[i].triggerCount;
    }
    return total;
  }

  get activeSceneName(): string {
    if (this.activeSceneIds.length === 0) {
      return '自由控制';
    }
    const scene = this.findScene(this.activeSceneIds[0]);
    return scene === undefined ? '自由控制' : scene.name;
  }

  energyRanking(limit: number): Device[] {
    const sorted = this.devices.slice().sort((a: Device, b: Device) => b.todayKwh - a.todayKwh);
    return sorted.slice(0, limit);
  }

  ruleRanking(limit: number): AutomationRule[] {
    const sorted = this.rules.slice().sort((a: AutomationRule, b: AutomationRule) => b.triggerCount - a.triggerCount);
    return sorted.slice(0, limit);
  }

  // ------------------------------------------------------------------ 设备操作

  toggleDevice(id: string): void {
    const device = this.findDevice(id);
    if (device === undefined || !device.controllable) {
      return;
    }
    const on = device.toggle();
    device.totalMinutes = device.totalMinutes + 1;
    this.addLog(LogLevel.DEVICE, device.name, on ? '设备已开启' : '设备已关闭');
    this.afterUserChange();
  }

  setPower(id: string, on: boolean): void {
    const device = this.findDevice(id);
    if (device === undefined || !device.controllable) {
      return;
    }
    device.setPower(on);
    this.addLog(LogLevel.DEVICE, device.name, on ? '设备已开启' : '设备已关闭');
    this.afterUserChange();
  }

  setBrightness(id: string, value: number): void {
    const device = this.findDevice(id);
    if (device === undefined) {
      return;
    }
    device.brightness = Math.round(value);
    if (device.brightness > 0) {
      device.setPower(true);
    }
    device.updatedAt = Date.now();
    this.addLog(LogLevel.DEVICE, device.name, '亮度调整为 ' + device.brightness.toString() + '%');
    this.afterUserChange();
  }

  setColorTemp(id: string, value: number): void {
    const device = this.findDevice(id);
    if (device === undefined) {
      return;
    }
    device.colorTemp = Math.round(value);
    device.updatedAt = Date.now();
    this.schedulePersist();
    this.bump();
  }

  setTargetTemp(id: string, value: number): void {
    const device = this.findDevice(id);
    if (device === undefined) {
      return;
    }
    device.targetTemp = Math.round(value);
    device.setPower(true);
    this.addLog(LogLevel.DEVICE, device.name, '目标温度设为 ' + device.targetTemp.toString() + '℃');
    this.afterUserChange();
  }

  setCurtain(id: string, value: number): void {
    const device = this.findDevice(id);
    if (device === undefined) {
      return;
    }
    device.openPercent = Math.round(value);
    device.power = device.openPercent > 0;
    device.updatedAt = Date.now();
    this.addLog(LogLevel.DEVICE, device.name, '开合度调整为 ' + device.openPercent.toString() + '%');
    this.afterUserChange();
  }

  setFanLevel(id: string, level: number): void {
    const device = this.findDevice(id);
    if (device === undefined) {
      return;
    }
    device.fanLevel = Math.max(1, Math.min(3, level));
    device.setPower(true);
    this.schedulePersist();
    this.bump();
  }

  renameDevice(id: string, name: string): void {
    const device = this.findDevice(id);
    if (device === undefined || name.length === 0) {
      return;
    }
    device.name = name;
    this.schedulePersist();
    this.bump();
  }

  private afterUserChange(): void {
    this.evaluateRules('用户操作');
    this.schedulePersist();
    this.bump();
  }

  // ------------------------------------------------------------------ 规则执行

  /**
   * 遍历所有启用规则并求值，命中则执行动作（按优先级降序，含冷却时间约束）
   */
  evaluateRules(source: string): void {
    const ctx = new EngineContext(this.devices, this.sensor, this.activeSceneIds, Date.now());
    const enabled = this.rules.filter((item: AutomationRule) => item.enabled)
      .sort((a: AutomationRule, b: AutomationRule) => b.priority - a.priority);
    for (let i = 0; i < enabled.length; i++) {
      const rule = enabled[i];
      if (!rule.canFire(ctx.now)) {
        continue;
      }
      if (!RuleEngine.evaluate(rule, ctx)) {
        continue;
      }
      rule.markFired(ctx.now);
      this.addLog(LogLevel.RULE, rule.name,
        '条件命中 → 执行 ' + rule.actions.length.toString() + ' 个动作（触发源：' + source + '）');
      this.executeActions(rule.actions, ctx, 1);
    }
  }

  private executeActions(actions: RuleAction[], ctx: EngineContext, depth: number): void {
    if (depth > AppConstants.MAX_RULE_DEPTH) {
      this.addLog(LogLevel.SYSTEM, '规则引擎', '联动层级超过上限，已中止执行');
      return;
    }
    for (let i = 0; i < actions.length; i++) {
      const action = actions[i];
      switch (action.type) {
        case ActionType.SET_POWER: {
          const device = ctx.findDevice(action.deviceId);
          if (device !== undefined) {
            device.setPower(action.value > 0);
          }
          break;
        }
        case ActionType.SET_BRIGHTNESS: {
          const device = ctx.findDevice(action.deviceId);
          if (device !== undefined) {
            device.brightness = Math.round(action.value);
            device.setPower(action.value > 0);
          }
          break;
        }
        case ActionType.SET_TEMPERATURE: {
          const device = ctx.findDevice(action.deviceId);
          if (device !== undefined) {
            device.targetTemp = Math.round(action.value);
            device.setPower(true);
          }
          break;
        }
        case ActionType.SET_CURTAIN: {
          const device = ctx.findDevice(action.deviceId);
          if (device !== undefined) {
            device.openPercent = Math.round(action.value);
            device.power = action.value > 0;
          }
          break;
        }
        case ActionType.EXECUTE_SCENE: {
          this.runSceneInternal(action.sceneId, depth + 1);
          break;
        }
        case ActionType.DELAY_POWER_OFF: {
          const device = ctx.findDevice(action.deviceId);
          if (device !== undefined) {
            const delay = Math.max(1, action.delaySec);
            this.addLog(LogLevel.SYSTEM, device.name, '已安排 ' + delay.toString() + ' 秒后自动关闭');
            setTimeout(() => {
              const target = this.findDevice(action.deviceId);
              if (target !== undefined) {
                target.setPower(false);
                this.addLog(LogLevel.DEVICE, target.name, '延时关闭已执行');
                this.evaluateRules('延时任务');
                this.schedulePersist();
                this.bump();
              }
            }, delay * 1000);
          }
          break;
        }
        default:
          break;
      }
    }
  }

  private runSceneInternal(sceneId: string, depth: number): void {
    if (depth > AppConstants.MAX_RULE_DEPTH) {
      return;
    }
    const scene = this.findScene(sceneId);
    if (scene === undefined) {
      return;
    }
    this.activeSceneIds = [scene.id];
    this.addLog(LogLevel.SCENE, scene.name, '场景执行（联动层级 ' + depth.toString() + '）');
    const ctx = new EngineContext(this.devices, this.sensor, this.activeSceneIds, Date.now());
    this.executeActions(scene.actions, ctx, depth);
  }

  applyScene(sceneId: string): boolean {
    const scene = this.findScene(sceneId);
    if (scene === undefined) {
      return false;
    }
    this.activeSceneIds = [scene.id];
    const ctx = new EngineContext(this.devices, this.sensor, this.activeSceneIds, Date.now());
    this.addLog(LogLevel.SCENE, scene.name, '执行 ' + scene.actions.length.toString() + ' 个动作');
    this.executeActions(scene.actions, ctx, 0);
    this.evaluateRules('场景「' + scene.name + '」');
    this.schedulePersist();
    this.bump();
    return true;
  }

  runRuleNow(id: string): boolean {
    const rule = this.findRule(id);
    if (rule === undefined) {
      return false;
    }
    const ctx = new EngineContext(this.devices, this.sensor, this.activeSceneIds, Date.now());
    rule.markFired(ctx.now);
    this.addLog(LogLevel.RULE, rule.name, '手动执行规则');
    this.executeActions(rule.actions, ctx, 1);
    this.schedulePersist();
    this.bump();
    return true;
  }

  // ------------------------------------------------------------------ 规则管理

  saveRule(rule: AutomationRule): void {
    const index = this.rules.findIndex((item: AutomationRule) => item.id === rule.id);
    if (index >= 0) {
      this.rules[index] = rule;
    } else {
      this.rules.push(rule);
    }
    this.addLog(LogLevel.SYSTEM, '规则管理', '已保存规则「' + rule.name + '」');
    this.schedulePersist();
    this.bump();
  }

  deleteRule(id: string): boolean {
    const index = this.rules.findIndex((item: AutomationRule) => item.id === id);
    if (index < 0) {
      return false;
    }
    const rule = this.rules[index];
    this.rules.splice(index, 1);
    this.addLog(LogLevel.SYSTEM, '规则管理', '已删除规则「' + rule.name + '」');
    this.schedulePersist();
    this.bump();
    return true;
  }

  toggleRule(id: string): void {
    const rule = this.findRule(id);
    if (rule === undefined) {
      return;
    }
    rule.enabled = !rule.enabled;
    this.addLog(LogLevel.SYSTEM, rule.name, rule.enabled ? '规则已启用' : '规则已停用');
    this.schedulePersist();
    this.bump();
  }

  // ------------------------------------------------------------------ 场景管理

  addScene(name: string, icon: string, accent: string): Scene {
    const scene = new Scene(name, icon, accent);
    this.scenes.push(scene);
    this.addLog(LogLevel.SCENE, '场景管理', '新建场景「' + name + '」');
    this.schedulePersist();
    this.bump();
    return scene;
  }

  deleteScene(id: string): boolean {
    const index = this.scenes.findIndex((item: Scene) => item.id === id);
    if (index < 0) {
      return false;
    }
    const scene = this.scenes[index];
    this.scenes.splice(index, 1);
    if (this.activeSceneIds.indexOf(id) >= 0) {
      this.activeSceneIds = [];
    }
    this.addLog(LogLevel.SCENE, '场景管理', '已删除场景「' + scene.name + '」');
    this.schedulePersist();
    this.bump();
    return true;
  }

  renameScene(id: string, name: string): void {
    const scene = this.findScene(id);
    if (scene === undefined || name.length === 0) {
      return;
    }
    scene.name = name;
    this.schedulePersist();
    this.bump();
  }

  addSceneAction(sceneId: string, action: RuleAction): boolean {
    const scene = this.findScene(sceneId);
    if (scene === undefined) {
      return false;
    }
    scene.actions.push(action);
    this.addLog(LogLevel.SCENE, scene.name, '已添加动作');
    this.schedulePersist();
    this.bump();
    return true;
  }

  removeSceneAction(sceneId: string, actionId: string): boolean {
    const scene = this.findScene(sceneId);
    if (scene === undefined) {
      return false;
    }
    const index = scene.actions.findIndex((item: RuleAction) => item.id === actionId);
    if (index < 0) {
      return false;
    }
    scene.actions.splice(index, 1);
    this.schedulePersist();
    this.bump();
    return true;
  }

  // ------------------------------------------------------------------ 环境与日志

  applySensorValues(temperature: number, humidity: number, lux: number, pm25: number, presence: boolean): void {
    this.sensor.temperature = Math.round(temperature * 10) / 10;
    this.sensor.humidity = Math.round(humidity);
    this.sensor.lux = Math.round(lux);
    this.sensor.pm25 = Math.round(pm25);
    this.sensor.presence = presence;
    this.sensor.updatedAt = Date.now();
    this.evaluateRules('环境变化');
    this.schedulePersist();
    this.bump();
  }

  addLog(level: LogLevel, source: string, message: string): void {
    const entry = new LogEntry(IdGen.next('log'), Date.now(), level, source, message);
    this.logs.unshift(entry);
    if (this.logs.length > AppConstants.MAX_LOG) {
      this.logs = this.logs.slice(0, AppConstants.MAX_LOG);
    }
  }

  clearLogs(): void {
    this.logs = [];
    this.addLog(LogLevel.SYSTEM, '日志', '事件日志已清空');
    this.schedulePersist();
    this.bump();
  }

  async resetAll(): Promise<void> {
    this.seedDefaults();
    await this.persistNow();
    this.bump();
  }

  updateSettings(familyName: string, autoSimulate: boolean, speed: number, notify: boolean): void {
    this.settings.familyName = familyName;
    this.settings.autoSimulate = autoSimulate;
    this.settings.speed = speed;
    this.settings.notifyEnabled = notify;
    this.addLog(LogLevel.SYSTEM, '设置', '偏好设置已更新');
    this.schedulePersist();
    this.bump();
  }
}
