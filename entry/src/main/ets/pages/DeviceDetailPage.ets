import { promptAction, router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppHeader } from '../components/AppHeader';
import { InfoRow } from '../components/InfoRow';
import { PowerSwitch } from '../components/PowerSwitch';
import { ValueSlider } from '../components/ValueSlider';
import { DeviceType } from '../model/DeviceModels';
import { HomeRepository } from '../service/HomeRepository';

interface DeviceParams {
  deviceId: string;
}

/**
 * 设备详情页：状态、参数调节与设备信息
 */
@Entry
@Component
struct DeviceDetailPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State deviceId: string = '';
  @State name: string = '未知设备';
  @State roomName: string = '';
  @State typeLabel: string = '';
  @State icon: string = '🔘';
  @State accent: string = AppTheme.ACCENT;
  @State power: boolean = false;
  @State stateText: string = '';
  @State controllable: boolean = true;
  @State isLight: boolean = false;
  @State isAc: boolean = false;
  @State isCurtain: boolean = false;
  @State isFan: boolean = false;
  @State isSensor: boolean = false;
  @State brightnessValue: number = 60;
  @State colorTemp: number = 4000;
  @State targetTemp: number = 26;
  @State openPercent: number = 50;
  @State fanLevel: number = 1;
  @State energy: string = '0.00';
  @State minutes: string = '0';
  @State updatedText: string = '';
  @State nameInput: string = '';
  @State sensorTemp: string = '';
  @State sensorHumidity: string = '';
  @State sensorLux: string = '';
  @State sensorPm: string = '';

  private repo: HomeRepository = HomeRepository.instance;

  aboutToAppear(): void {
    const params = router.getParams() as DeviceParams;
    if (params !== undefined && params.deviceId !== undefined) {
      this.deviceId = params.deviceId;
    }
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  onDataChanged(): void {
    this.sync();
  }

  sync(): void {
    const device = this.repo.findDevice(this.deviceId);
    const sensor = this.repo.sensor;
    this.sensorTemp = DateUtil.round1(sensor.temperature);
    this.sensorHumidity = sensor.humidity.toString();
    this.sensorLux = sensor.lux.toString();
    this.sensorPm = sensor.pm25.toString();
    if (device === undefined) {
      this.name = '设备不存在';
      return;
    }
    this.name = device.name;
    this.nameInput = device.name;
    this.roomName = device.roomName;
    this.typeLabel = device.typeLabel;
    this.icon = device.iconText;
    this.accent = device.accentColor;
    this.power = device.power;
    this.stateText = device.stateText;
    this.controllable = device.controllable;
    this.isLight = device.type === DeviceType.LIGHT;
    this.isAc = device.type === DeviceType.AC;
    this.isCurtain = device.type === DeviceType.CURTAIN;
    this.isFan = device.hasFanLevel();
    this.isSensor = device.type === DeviceType.SENSOR;
    this.brightnessValue = device.brightness;
    this.colorTemp = device.colorTemp;
    this.targetTemp = device.targetTemp;
    this.openPercent = device.openPercent;
    this.fanLevel = device.fanLevel;
    this.energy = DateUtil.round2(device.todayKwh);
    this.minutes = device.totalMinutes.toString();
    this.updatedText = device.updatedAt > 0 ? DateUtil.timeWithSecond(device.updatedAt) : '尚未操作';
  }

  private colorTempLabel(): string {
    if (this.colorTemp < 3300) {
      return '暖光 ' + this.colorTemp.toString() + 'K';
    }
    if (this.colorTemp < 5000) {
      return '自然光 ' + this.colorTemp.toString() + 'K';
    }
    return '冷光 ' + this.colorTemp.toString() + 'K';
  }

  @Builder
  fanButton(level: number, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.fanLevel === level ? AppTheme.TEXT : AppTheme.TEXT_SUB)
      .padding({ left: 14, right: 14, top: 6, bottom: 6 })
      .borderRadius(12)
      .backgroundColor(this.fanLevel === level ? this.accent : AppTheme.CARD_ALT)
      .margin({ right: 8 })
      .onClick(() => {
        this.repo.setFanLevel(this.deviceId, level);
        this.sync();
      })
  }

  build() {
    Column() {
      AppHeader({
        title: '设备详情',
        subtitle: this.roomName + ' · ' + this.typeLabel,
        showBack: true,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 14 }) {
          // 主状态卡
          Column({ space: 14 }) {
            Row() {
              Text(this.icon)
                .fontSize(30)
                .width(60)
                .height(60)
                .textAlign(TextAlign.Center)
                .borderRadius(18)
                .backgroundColor(this.power ? this.accent + '2E' : AppTheme.CARD_ALT)
              Column({ space: 5 }) {
                Text(this.name)
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppTheme.TEXT)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(this.stateText)
                  .fontSize(11)
                  .fontColor(this.power ? this.accent : AppTheme.TEXT_MUTE)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: 12 })
              if (this.controllable) {
                PowerSwitch({
                  checked: this.power,
                  accent: this.accent,
                  onSwitch: (next: boolean) => {
                    this.repo.setPower(this.deviceId, next);
                    this.sync();
                  }
                })
              }
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            if (this.isSensor) {
              Row({ space: 8 }) {
                this.sensorPill('温度', this.sensorTemp + '℃')
                this.sensorPill('湿度', this.sensorHumidity + '%')
                this.sensorPill('光照', this.sensorLux + 'lx')
                this.sensorPill('PM2.5', this.sensorPm)
              }
              .width('100%')
            }
          }
          .width('100%')
          .padding(16)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 参数调节
          if (this.controllable && (this.isLight || this.isAc || this.isCurtain || this.isFan)) {
            Column({ space: 14 }) {
              Text('参数调节')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
                .width('100%')
              if (this.isLight) {
                ValueSlider({
                  label: '亮度',
                  value: this.brightnessValue,
                  min: 1,
                  max: 100,
                  unit: '%',
                  accent: this.accent,
                  onValue: (value: number) => {
                    this.brightnessValue = Math.round(value);
                  },
                  onFinish: (value: number) => {
                    this.repo.setBrightness(this.deviceId, value);
                    this.sync();
                  }
                })
                ValueSlider({
                  label: '色温',
                  value: this.colorTemp,
                  min: 2700,
                  max: 6500,
                  step: 100,
                  accent: this.accent,
                  customText: this.colorTempLabel(),
                  onValue: (value: number) => {
                    this.colorTemp = Math.round(value);
                  },
                  onFinish: (value: number) => {
                    this.repo.setColorTemp(this.deviceId, value);
                    this.sync();
                  }
                })
              }
              if (this.isAc) {
                ValueSlider({
                  label: '目标温度',
                  value: this.targetTemp,
                  min: 16,
                  max: 30,
                  unit: '℃',
                  accent: this.accent,
                  onValue: (value: number) => {
                    this.targetTemp = Math.round(value);
                  },
                  onFinish: (value: number) => {
                    this.repo.setTargetTemp(this.deviceId, value);
                    this.sync();
                  }
                })
              }
              if (this.isCurtain) {
                ValueSlider({
                  label: '开合度',
                  value: this.openPercent,
                  min: 0,
                  max: 100,
                  unit: '%',
                  accent: this.accent,
                  onValue: (value: number) => {
                    this.openPercent = Math.round(value);
                  },
                  onFinish: (value: number) => {
                    this.repo.setCurtain(this.deviceId, value);
                    this.sync();
                  }
                })
              }
              if (this.isFan) {
                Row() {
                  Text('风速档位')
                    .fontSize(12)
                    .fontColor(AppTheme.TEXT_SUB)
                    .layoutWeight(1)
                  Row() {
                    this.fanButton(1, '低风')
                    this.fanButton(2, '中风')
                    this.fanButton(3, '高风')
                  }
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.CARD)
            .border({ width: 1, color: AppTheme.BORDER })
          }

          // 设备信息
          Column() {
            Text('设备信息')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')
              .margin({ bottom: 4 })
            InfoRow({ label: '设备编号', value: this.deviceId })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '所属房间', value: this.roomName })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '今日能耗', value: this.energy + ' kWh', valueColor: AppTheme.AMBER })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '累计运行', value: this.minutes + ' 分钟' })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '最近更新', value: this.updatedText, valueColor: AppTheme.TEXT_SUB })
          }
          .width('100%')
          .padding(16)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 重命名
          Column({ space: 10 }) {
            Text('设备名称')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')
            Row({ space: 10 }) {
              TextInput({ text: this.nameInput, placeholder: '请输入名称' })
                .layoutWeight(1)
                .height(40)
                .fontSize(13)
                .fontColor(AppTheme.TEXT)
                .placeholderColor(AppTheme.TEXT_MUTE)
                .backgroundColor(AppTheme.CARD_ALT)
                .borderRadius(10)
                .onChange((value: string) => {
                  this.nameInput = value;
                })
              Text('保存')
                .fontSize(12)
                .fontColor(AppTheme.BG)
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .borderRadius(10)
                .backgroundColor(AppTheme.ACCENT)
                .onClick(() => {
                  if (this.nameInput.length === 0) {
                    promptAction.showToast({ message: '名称不能为空', duration: 1500 });
                    return;
                  }
                  this.repo.renameDevice(this.deviceId, this.nameInput);
                  promptAction.showToast({ message: '名称已更新', duration: 1500 });
                  this.sync();
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })
          .margin({ bottom: 20 })
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 8 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG)
  }

  @Builder
  sensorPill(label: string, value: string) {
    Column({ space: 2 }) {
      Text(label)
        .fontSize(9)
        .fontColor(AppTheme.TEXT_MUTE)
      Text(value)
        .fontSize(12)
        .fontColor(AppTheme.ACCENT)
    }
    .layoutWeight(1)
    .padding({ top: 8, bottom: 8 })
    .borderRadius(10)
    .backgroundColor(AppTheme.CARD_ALT)
  }
}

