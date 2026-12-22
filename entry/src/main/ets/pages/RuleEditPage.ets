import { promptAction, router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppHeader } from '../components/AppHeader';
import { Device } from '../model/DeviceModels';
import {
  AutomationRule,
  CompareOp,
  ConditionType,
  MatchMode,
  PropertyKeys,
  RuleAction,
  RuleCondition
} from '../model/RuleModels';
import { Scene } from '../model/SceneModels';
import { HomeRepository } from '../service/HomeRepository';
import { RuleFormatter } from '../service/RuleFormatter';

interface RuleEditParams {
  ruleId: string;
}

const COND_SENSOR: string = 'SENSOR_RANGE';
const COND_DEVICE: string = 'DEVICE_POWER';
const COND_TIME: string = 'TIME_RANGE';
const COND_PRESENCE: string = 'PRESENCE';
const COND_SCENE: string = 'SCENE_ACTIVE';

/**
 * 规则编辑页：条件构建器 + 动作构建器
 */
@Entry
@Component
struct RuleEditPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State ruleId: string = '';
  @State ruleName: string = '';
  @State matchMode: string = 'ALL';
  @State priority: number = 5;
  @State cooldown: number = 120;
  @State conditions: RuleCondition[] = [];
  @State actions: RuleAction[] = [];
  @State devices: Device[] = [];
  @State scenes: Scene[] = [];

  @State condType: string = COND_SENSOR;
  @State condProp: string = PropertyKeys.TEMPERATURE;
  @State condOp: string = 'GT';
  @State condValue: number = 28;
  @State condDeviceIndex: number = 0;
  @State condSceneIndex: number = 0;
  @State condStart: number = 60;
  @State condEnd: number = 300;
  @State condPowerOn: boolean = true;
  @State condPresent: boolean = true;

  @State actType: string = 'SET_POWER';
  @State actDeviceIndex: number = 0;
  @State actSceneIndex: number = 0;
  @State actValue: number = 50;
  @State actDelay: number = 60;
  @State actPowerOn: boolean = true;

  private repo: HomeRepository = HomeRepository.instance;

  aboutToAppear(): void {
    this.devices = this.repo.devices;
    this.scenes = this.repo.scenes;
    const params = router.getParams() as RuleEditParams;
    if (params !== undefined && params.ruleId !== undefined && params.ruleId.length > 0) {
      this.ruleId = params.ruleId;
      const rule = this.repo.findRule(this.ruleId);
      if (rule !== undefined) {
        this.ruleName = rule.name;
        this.matchMode = rule.matchMode === MatchMode.ANY ? 'ANY' : 'ALL';
        this.priority = rule.priority;
        this.cooldown = rule.cooldownSec;
        this.conditions = rule.conditions.map((item: RuleCondition) => RuleCondition.fromDto(item.toDto()));
        this.actions = rule.actions.map((item: RuleAction) => RuleAction.fromDto(item.toDto()));
      }
    }
  }

  onDataChanged(): void {
    // 编辑中不主动覆盖用户输入，仅同步设备/场景名称缓存
  }

  private deviceOptions(): SelectOption[] {
    const list: SelectOption[] = [];
    for (let i = 0; i < this.devices.length; i++) {
      const option: SelectOption = { value: this.devices[i].name };
      list.push(option);
    }
    return list;
  }

  private sceneOptions(): SelectOption[] {
    const list: SelectOption[] = [];
    for (let i = 0; i < this.scenes.length; i++) {
      const option: SelectOption = { value: this.scenes[i].name };
      list.push(option);
    }
    return list;
  }

  private deviceNameAt(index: number): string {
    if (index < 0 || index >= this.devices.length) {
      return '暂无设备';
    }
    return this.devices[index].name;
  }

  private sceneNameAt(index: number): string {
    if (index < 0 || index >= this.scenes.length) {
      return '暂无场景';
    }
    return this.scenes[index].name;
  }

  private addCondition(): void {
    let cond: RuleCondition;
    if (this.condType === COND_SENSOR) {
      cond = RuleCondition.sensor(this.condProp, this.condOp as CompareOp, this.condValue);
    } else if (this.condType === COND_DEVICE) {
      cond = new RuleCondition(ConditionType.DEVICE_POWER);
      if (this.devices.length > 0 && this.condDeviceIndex < this.devices.length) {
        cond.targetId = this.devices[this.condDeviceIndex].id;
      }
      cond.op = CompareOp.EQ;
      cond.value = this.condPowerOn ? 1 : 0;
    } else if (this.condType === COND_TIME) {
      cond = RuleCondition.timeRange(this.condStart, this.condEnd);
    } else if (this.condType === COND_PRESENCE) {
      cond = new RuleCondition(ConditionType.PRESENCE);
      cond.op = CompareOp.EQ;
      cond.value = this.condPresent ? 1 : 0;
    } else {
      cond = new RuleCondition(ConditionType.SCENE_ACTIVE);
      if (this.scenes.length > 0 && this.condSceneIndex < this.scenes.length) {
        cond.targetId = this.scenes[this.condSceneIndex].id;
      }
    }
    this.conditions.push(cond);
    this.conditions = this.conditions.slice();
    promptAction.showToast({ message: '条件已添加', duration: 1200 });
  }

  private addAction(): void {
    let action: RuleAction;
    const deviceId = this.devices.length > 0 && this.actDeviceIndex < this.devices.length ?
      this.devices[this.actDeviceIndex].id : '';
    if (this.actType === 'SET_POWER') {
      action = RuleAction.power(deviceId, this.actPowerOn);
    } else if (this.actType === 'SET_BRIGHTNESS') {
      action = RuleAction.brightness(deviceId, this.actValue);
    } else if (this.actType === 'SET_TEMPERATURE') {
      action = RuleAction.temperature(deviceId, this.actValue);
    } else if (this.actType === 'SET_CURTAIN') {
      action = RuleAction.curtain(deviceId, this.actValue);
    } else if (this.actType === 'EXECUTE_SCENE') {
      const sceneId = this.scenes.length > 0 && this.actSceneIndex < this.scenes.length ?
        this.scenes[this.actSceneIndex].id : '';
      action = RuleAction.scene(sceneId);
    } else {
      action = RuleAction.delayOff(deviceId, this.actDelay);
    }
    this.actions.push(action);
    this.actions = this.actions.slice();
    promptAction.showToast({ message: '动作已添加', duration: 1200 });
  }

  private saveRule(): void {
    if (this.ruleName.length === 0) {
      promptAction.showToast({ message: '请填写规则名称', duration: 1500 });
      return;
    }
    if (this.conditions.length === 0) {
      promptAction.showToast({ message: '至少需要 1 个条件', duration: 1500 });
      return;
    }
    if (this.actions.length === 0) {
      promptAction.showToast({ message: '至少需要 1 个动作', duration: 1500 });
      return;
    }
    const existing = this.ruleId.length > 0 ? this.repo.findRule(this.ruleId) : undefined;
    const rule = new AutomationRule(this.ruleName);
    if (existing !== undefined) {
      rule.id = existing.id;
      rule.enabled = existing.enabled;
      rule.triggerCount = existing.triggerCount;
      rule.lastTriggeredAt = existing.lastTriggeredAt;
      rule.createdAt = existing.createdAt;
      rule.builtin = existing.builtin;
    }
    rule.matchMode = this.matchMode === 'ANY' ? MatchMode.ANY : MatchMode.ALL;
    rule.priority = this.priority;
    rule.cooldownSec = this.cooldown;
    rule.conditions = this.conditions.slice();
    rule.actions = this.actions.slice();
    this.repo.saveRule(rule);
    promptAction.showToast({ message: '规则已保存', duration: 1500 });
    router.back();
  }

  private confirmDelete(): void {
    promptAction.showDialog({
      title: '删除规则',
      message: '确认删除这条规则吗？',
      buttons: [
        { text: '取消', color: AppTheme.TEXT_SUB },
        { text: '删除', color: AppTheme.RED }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.repo.deleteRule(this.ruleId);
        router.back();
      }
    });
  }

  @Builder
  condTypeChip(type: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.condType === type ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(10)
      .backgroundColor(this.condType === type ? AppTheme.ACCENT : AppTheme.CARD_ALT)
      .margin({ right: 6, bottom: 6 })
      .onClick(() => {
        this.condType = type;
      })
  }

  @Builder
  sensorPropChip(prop: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.condProp === prop ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .borderRadius(9)
      .backgroundColor(this.condProp === prop ? AppTheme.BLUE : AppTheme.CARD_ALT)
      .margin({ right: 6, bottom: 6 })
      .onClick(() => {
        this.condProp = prop;
        if (prop === PropertyKeys.TEMPERATURE) {
          this.condValue = 28;
        } else if (prop === PropertyKeys.HUMIDITY) {
          this.condValue = 35;
        } else if (prop === PropertyKeys.LUX) {
          this.condValue = 40;
        } else {
          this.condValue = 75;
        }
      })
  }

  @Builder
  opChip(op: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.condOp === op ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .borderRadius(9)
      .backgroundColor(this.condOp === op ? AppTheme.AMBER : AppTheme.CARD_ALT)
      .margin({ right: 6 })
      .onClick(() => {
        this.condOp = op;
      })
  }

  @Builder
  actTypeChip(type: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.actType === type ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(10)
      .backgroundColor(this.actType === type ? AppTheme.PURPLE : AppTheme.CARD_ALT)
      .margin({ right: 6, bottom: 6 })
      .onClick(() => {
        this.actType = type;
        if (type === 'SET_BRIGHTNESS') {
          this.actValue = 50;
        } else if (type === 'SET_TEMPERATURE') {
          this.actValue = 26;
        } else if (type === 'SET_CURTAIN') {
          this.actValue = 60;
        }
      })
  }

  build() {
    Column() {
      AppHeader({
        title: this.ruleId.length > 0 ? '编辑规则' : '新建规则',
        subtitle: this.conditions.length.toString() + ' 个条件 · ' + this.actions.length.toString() + ' 个动作',
        showBack: true,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 基本信息
          Column({ space: 10 }) {
            Text('规则名称')
              .fontSize(12)
              .fontColor(AppTheme.TEXT)
              .width('100%')
            TextInput({ text: this.ruleName, placeholder: '例如：温度高于28度自动开空调' })
              .height(42)
              .fontSize(13)
              .fontColor(AppTheme.TEXT)
              .placeholderColor(AppTheme.TEXT_MUTE)
              .backgroundColor(AppTheme.CARD_ALT)
              .borderRadius(10)
              .onChange((value: string) => {
                this.ruleName = value;
              })
            Row({ space: 8 }) {
              Text('匹配方式')
                .fontSize(11)
                .fontColor(AppTheme.TEXT_SUB)
                .width(64)
              Text('全部满足')
                .fontSize(11)
                .fontColor(this.matchMode === 'ALL' ? AppTheme.BG : AppTheme.TEXT_SUB)
                .padding({ left: 12, right: 12, top: 5, bottom: 5 })
                .borderRadius(9)
                .backgroundColor(this.matchMode === 'ALL' ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                .onClick(() => {
                  this.matchMode = 'ALL';
                })
              Text('任一满足')
                .fontSize(11)
                .fontColor(this.matchMode === 'ANY' ? AppTheme.BG : AppTheme.TEXT_SUB)
                .padding({ left: 12, right: 12, top: 5, bottom: 5 })
                .borderRadius(9)
                .backgroundColor(this.matchMode === 'ANY' ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                .onClick(() => {
                  this.matchMode = 'ANY';
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 条件区
          Column({ space: 10 }) {
            Row() {
              Text('触发条件')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
              Blank()
              Text(this.conditions.length.toString() + ' 项')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
            }
            .width('100%')

            if (this.conditions.length === 0) {
              Text('还没有条件，请在下方添加')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
                .width('100%')
            }

            ForEach(this.conditions, (cond: RuleCondition, index: number) => {
              Row({ space: 8 }) {
                Text('当')
                  .fontSize(9)
                  .fontColor(AppTheme.ACCENT)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .borderRadius(6)
                  .backgroundColor('#173A33')
                Text(RuleFormatter.conditionText(cond, this.devices, this.scenes))
                  .fontSize(11)
                  .fontColor(AppTheme.TEXT_SUB)
                  .layoutWeight(1)
                  .maxLines(2)
                Text('删除')
                  .fontSize(10)
                  .fontColor(AppTheme.RED)
                  .onClick(() => {
                    this.conditions.splice(index, 1);
                    this.conditions = this.conditions.slice();
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .padding({ top: 6, bottom: 6 })
            }, (cond: RuleCondition) => cond.id)

            Divider().color(AppTheme.BORDER)

            Text('添加条件')
              .fontSize(11)
              .fontColor(AppTheme.TEXT)
              .width('100%')

            Row() {
              this.condTypeChip(COND_SENSOR, '传感器')
              this.condTypeChip(COND_DEVICE, '设备状态')
              this.condTypeChip(COND_TIME, '时间段')
            }
            .width('100%')
            Row() {
              this.condTypeChip(COND_PRESENCE, '人体存在')
              this.condTypeChip(COND_SCENE, '场景激活')
            }
            .width('100%')

            if (this.condType === COND_SENSOR) {
              Column({ space: 8 }) {
                Row() {
                  this.sensorPropChip(PropertyKeys.TEMPERATURE, '温度')
                  this.sensorPropChip(PropertyKeys.HUMIDITY, '湿度')
                }
                .width('100%')
                Row() {
                  this.sensorPropChip(PropertyKeys.LUX, '光照')
                  this.sensorPropChip(PropertyKeys.PM25, 'PM2.5')
                }
                .width('100%')
                Row({ space: 4 }) {
                  this.opChip('GT', '高于')
                  this.opChip('LT', '低于')
                  this.opChip('EQ', '等于')
                }
                .width('100%')
                Row() {
                  Text('阈值 ' + this.condValue.toString() + PropertyKeys.sensorUnit(this.condProp))
                    .fontSize(10)
                    .fontColor(AppTheme.TEXT_SUB)
                    .width(96)
                  Slider({
                    value: this.condValue,
                    min: PropertyKeys.sensorMin(this.condProp),
                    max: PropertyKeys.sensorMax(this.condProp),
                    step: 1
                  })
                    .layoutWeight(1)
                    .selectedColor(AppTheme.ACCENT)
                    .trackColor(AppTheme.CARD_ALT)
                    .onChange((value: number) => {
                      this.condValue = Math.round(value);
                    })
                }
                .width('100%')
              }
              .width('100%')
            }

            if (this.condType === COND_DEVICE) {
              Column({ space: 8 }) {
                Select(this.deviceOptions())
                  .selected(this.condDeviceIndex)
                  .value(this.deviceNameAt(this.condDeviceIndex))
                  .font({ size: 12 })
                  .fontColor(AppTheme.TEXT)
                  .backgroundColor(AppTheme.CARD_ALT)
                  .width('100%')
                  .onSelect((index: number) => {
                    this.condDeviceIndex = index;
                  })
                Row({ space: 6 }) {
                  Text('状态为')
                    .fontSize(11)
                    .fontColor(AppTheme.TEXT_SUB)
                  Text('已开启')
                    .fontSize(11)
                    .fontColor(this.condPowerOn ? AppTheme.BG : AppTheme.TEXT_SUB)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .borderRadius(9)
                    .backgroundColor(this.condPowerOn ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                    .onClick(() => {
                      this.condPowerOn = true;
                    })
                  Text('已关闭')
                    .fontSize(11)
                    .fontColor(!this.condPowerOn ? AppTheme.BG : AppTheme.TEXT_SUB)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .borderRadius(9)
                    .backgroundColor(!this.condPowerOn ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                    .onClick(() => {
                      this.condPowerOn = false;
                    })
                }
                .width('100%')
              }
              .width('100%')
            }

            if (this.condType === COND_TIME) {
              Column({ space: 6 }) {
                Row() {
                  Text('开始 ' + DateUtil.minutesToLabel(this.condStart))
                    .fontSize(10)
                    .fontColor(AppTheme.TEXT_SUB)
                    .width(90)
                  Slider({ value: this.condStart, min: 0, max: 1410, step: 30 })
                    .layoutWeight(1)
                    .selectedColor(AppTheme.AMBER)
                    .trackColor(AppTheme.CARD_ALT)
                    .onChange((value: number) => {
                      this.condStart = Math.round(value);
                    })
                }
                .width('100%')
                Row() {
                  Text('结束 ' + DateUtil.minutesToLabel(this.condEnd))
                    .fontSize(10)
                    .fontColor(AppTheme.TEXT_SUB)
                    .width(90)
                  Slider({ value: this.condEnd, min: 30, max: 1440, step: 30 })
                    .layoutWeight(1)
                    .selectedColor(AppTheme.AMBER)
                    .trackColor(AppTheme.CARD_ALT)
                    .onChange((value: number) => {
                      this.condEnd = Math.round(value);
                    })
                }
                .width('100%')
              }
              .width('100%')
            }

            if (this.condType === COND_PRESENCE) {
              Row({ space: 6 }) {
                Text('检测到')
                  .fontSize(11)
                  .fontColor(AppTheme.TEXT_SUB)
                Text('有人在家')
                  .fontSize(11)
                  .fontColor(this.condPresent ? AppTheme.BG : AppTheme.TEXT_SUB)
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .borderRadius(9)
                  .backgroundColor(this.condPresent ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                  .onClick(() => {
                    this.condPresent = true;
                  })
                Text('无人在家')
                  .fontSize(11)
                  .fontColor(!this.condPresent ? AppTheme.BG : AppTheme.TEXT_SUB)
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .borderRadius(9)
                  .backgroundColor(!this.condPresent ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                  .onClick(() => {
                    this.condPresent = false;
                  })
              }
              .width('100%')
            }

            if (this.condType === COND_SCENE) {
              Select(this.sceneOptions())
                .selected(this.condSceneIndex)
                .value(this.sceneNameAt(this.condSceneIndex))
                .font({ size: 12 })
                .fontColor(AppTheme.TEXT)
                .backgroundColor(AppTheme.CARD_ALT)
                .width('100%')
                .onSelect((index: number) => {
                  this.condSceneIndex = index;
                })
            }

            Text('+ 添加到条件列表')
              .fontSize(11)
              .fontColor(AppTheme.ACCENT)
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 8, bottom: 8 })
              .borderRadius(10)
              .border({ width: 1, color: AppTheme.ACCENT + '55' })
              .onClick(() => {
                this.addCondition();
              })
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 动作区
          Column({ space: 10 }) {
            Row() {
              Text('执行动作')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
              Blank()
              Text(this.actions.length.toString() + ' 项')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
            }
            .width('100%')

            if (this.actions.length === 0) {
              Text('还没有动作，请在下方添加')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
                .width('100%')
            }

            ForEach(this.actions, (action: RuleAction, index: number) => {
              Row({ space: 8 }) {
                Text('则')
                  .fontSize(9)
                  .fontColor(AppTheme.BLUE)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .borderRadius(6)
                  .backgroundColor('#182842')
                Text(RuleFormatter.actionText(action, this.devices, this.scenes))
                  .fontSize(11)
                  .fontColor(AppTheme.TEXT_SUB)
                  .layoutWeight(1)
                  .maxLines(2)
                Text('删除')
                  .fontSize(10)
                  .fontColor(AppTheme.RED)
                  .onClick(() => {
                    this.actions.splice(index, 1);
                    this.actions = this.actions.slice();
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .padding({ top: 6, bottom: 6 })
            }, (action: RuleAction) => action.id)

            Divider().color(AppTheme.BORDER)

            Text('添加动作')
              .fontSize(11)
              .fontColor(AppTheme.TEXT)
              .width('100%')

            Row() {
              this.actTypeChip('SET_POWER', '开关设备')
              this.actTypeChip('SET_BRIGHTNESS', '设置亮度')
            }
            .width('100%')
            Row() {
              this.actTypeChip('SET_TEMPERATURE', '设置温度')
              this.actTypeChip('SET_CURTAIN', '设置开合')
            }
            .width('100%')
            Row() {
              this.actTypeChip('EXECUTE_SCENE', '执行场景')
              this.actTypeChip('DELAY_POWER_OFF', '延时关闭')
            }
            .width('100%')

            if (this.actType === 'EXECUTE_SCENE') {
              Select(this.sceneOptions())
                .selected(this.actSceneIndex)
                .value(this.sceneNameAt(this.actSceneIndex))
                .font({ size: 12 })
                .fontColor(AppTheme.TEXT)
                .backgroundColor(AppTheme.CARD_ALT)
                .width('100%')
                .onSelect((index: number) => {
                  this.actSceneIndex = index;
                })
            } else {
              Select(this.deviceOptions())
                .selected(this.actDeviceIndex)
                .value(this.deviceNameAt(this.actDeviceIndex))
                .font({ size: 12 })
                .fontColor(AppTheme.TEXT)
                .backgroundColor(AppTheme.CARD_ALT)
                .width('100%')
                .onSelect((index: number) => {
                  this.actDeviceIndex = index;
                })
            }

            if (this.actType === 'SET_POWER') {
              Row({ space: 6 }) {
                Text('动作为')
                  .fontSize(11)
                  .fontColor(AppTheme.TEXT_SUB)
                Text('开启')
                  .fontSize(11)
                  .fontColor(this.actPowerOn ? AppTheme.BG : AppTheme.TEXT_SUB)
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .borderRadius(9)
                  .backgroundColor(this.actPowerOn ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                  .onClick(() => {
                    this.actPowerOn = true;
                  })
                Text('关闭')
                  .fontSize(11)
                  .fontColor(!this.actPowerOn ? AppTheme.BG : AppTheme.TEXT_SUB)
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .borderRadius(9)
                  .backgroundColor(!this.actPowerOn ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                  .onClick(() => {
                    this.actPowerOn = false;
                  })
              }
              .width('100%')
            }

            if (this.actType === 'SET_BRIGHTNESS') {
              Row() {
                Text('亮度 ' + this.actValue.toString() + '%')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_SUB)
                  .width(80)
                Slider({ value: this.actValue, min: 1, max: 100, step: 1 })
                  .layoutWeight(1)
                  .selectedColor(AppTheme.AMBER)
                  .trackColor(AppTheme.CARD_ALT)
                  .onChange((value: number) => {
                    this.actValue = Math.round(value);
                  })
              }
              .width('100%')
            }

            if (this.actType === 'SET_TEMPERATURE') {
              Row() {
                Text('温度 ' + this.actValue.toString() + '℃')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_SUB)
                  .width(80)
                Slider({ value: this.actValue, min: 16, max: 30, step: 1 })
                  .layoutWeight(1)
                  .selectedColor(AppTheme.BLUE)
                  .trackColor(AppTheme.CARD_ALT)
                  .onChange((value: number) => {
                    this.actValue = Math.round(value);
                  })
              }
              .width('100%')
            }

            if (this.actType === 'SET_CURTAIN') {
              Row() {
                Text('开合 ' + this.actValue.toString() + '%')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_SUB)
                  .width(80)
                Slider({ value: this.actValue, min: 0, max: 100, step: 1 })
                  .layoutWeight(1)
                  .selectedColor(AppTheme.PURPLE)
                  .trackColor(AppTheme.CARD_ALT)
                  .onChange((value: number) => {
                    this.actValue = Math.round(value);
                  })
              }
              .width('100%')
            }

            if (this.actType === 'DELAY_POWER_OFF') {
              Row() {
                Text('延时 ' + this.actDelay.toString() + 's')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_SUB)
                  .width(80)
                Slider({ value: this.actDelay, min: 10, max: 300, step: 10 })
                  .layoutWeight(1)
                  .selectedColor(AppTheme.RED)
                  .trackColor(AppTheme.CARD_ALT)
                  .onChange((value: number) => {
                    this.actDelay = Math.round(value);
                  })
              }
              .width('100%')
            }

            Text('+ 添加到动作列表')
              .fontSize(11)
              .fontColor(AppTheme.BLUE)
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 8, bottom: 8 })
              .borderRadius(10)
              .border({ width: 1, color: AppTheme.BLUE + '55' })
              .onClick(() => {
                this.addAction();
              })
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 高级设置
          Column({ space: 10 }) {
            Text('高级设置')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')
            Row() {
              Text('优先级 ' + this.priority.toString())
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width(80)
              Slider({ value: this.priority, min: 1, max: 9, step: 1 })
                .layoutWeight(1)
                .selectedColor(AppTheme.ACCENT)
                .trackColor(AppTheme.CARD_ALT)
                .onChange((value: number) => {
                  this.priority = Math.round(value);
                })
            }
            .width('100%')
            Row() {
              Text('冷却 ' + this.cooldown.toString() + 's')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width(80)
              Slider({ value: this.cooldown, min: 0, max: 600, step: 10 })
                .layoutWeight(1)
                .selectedColor(AppTheme.ACCENT)
                .trackColor(AppTheme.CARD_ALT)
                .onChange((value: number) => {
                  this.cooldown = Math.round(value);
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 操作按钮
          Row({ space: 10 }) {
            if (this.ruleId.length > 0) {
              Text('删除规则')
                .fontSize(12)
                .fontColor(AppTheme.RED)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 11, bottom: 11 })
                .borderRadius(12)
                .border({ width: 1, color: AppTheme.RED + '55' })
                .onClick(() => {
                  this.confirmDelete();
                })
            }
            Text('保存规则')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.BG)
              .layoutWeight(2)
              .textAlign(TextAlign.Center)
              .padding({ top: 11, bottom: 11 })
              .borderRadius(12)
              .backgroundColor(AppTheme.ACCENT)
              .onClick(() => {
                this.saveRule();
              })
          }
          .width('100%')
          .margin({ bottom: 24 })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 6 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG)
  }
}

