import { promptAction, router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppHeader } from '../components/AppHeader';
import { LogRow } from '../components/LogRow';
import { PowerSwitch } from '../components/PowerSwitch';
import { LogEntry } from '../model/LogModels';
import { HomeRepository } from '../service/HomeRepository';
import { SimulatorService } from '../service/SimulatorService';

/**
 * 环境仿真页：手动注入环境数据，观察规则自动联动
 */
@Entry
@Component
struct SimulationPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State temperature: number = 26;
  @State humidity: number = 50;
  @State lux: number = 200;
  @State pm25: number = 30;
  @State presence: boolean = true;
  @State comfort: string = '舒适';
  @State running: boolean = false;
  @State speed: number = 1;
  @State logs: LogEntry[] = [];
  @State dirty: boolean = true;

  private repo: HomeRepository = HomeRepository.instance;

  aboutToAppear(): void {
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  onDataChanged(): void {
    this.running = SimulatorService.instance.running;
    this.speed = this.repo.settings.speed;
    this.logs = this.repo.logs.slice(0, 5);
    if (!this.dirty) {
      this.pullSensor();
    }
  }

  sync(): void {
    this.pullSensor();
    this.running = SimulatorService.instance.running;
    this.speed = this.repo.settings.speed;
    this.logs = this.repo.logs.slice(0, 5);
  }

  private pullSensor(): void {
    this.temperature = Math.round(this.repo.sensor.temperature * 10) / 10;
    this.humidity = this.repo.sensor.humidity;
    this.lux = this.repo.sensor.lux;
    this.pm25 = this.repo.sensor.pm25;
    this.presence = this.repo.sensor.presence;
    this.comfort = this.repo.sensor.comfortText;
  }

  private applyValues(): void {
    this.repo.applySensorValues(this.temperature, this.humidity, this.lux, this.pm25, this.presence);
    this.dirty = false;
    this.comfort = this.repo.sensor.comfortText;
    promptAction.showToast({ message: '环境数据已注入，规则已重新求值', duration: 1800 });
  }

  @Builder
  metric(label: string, value: string, accent: string) {
    Column({ space: 3 }) {
      Text(label)
        .fontSize(9)
        .fontColor(AppTheme.TEXT_MUTE)
      Text(value)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(accent)
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .borderRadius(12)
    .backgroundColor(AppTheme.CARD_ALT)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  speedChip(value: number) {
    Text(value.toString() + 'x')
      .fontSize(11)
      .fontColor(this.speed === value ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 12, right: 12, top: 5, bottom: 5 })
      .borderRadius(9)
      .backgroundColor(this.speed === value ? AppTheme.ACCENT : AppTheme.CARD_ALT)
      .margin({ right: 6 })
      .onClick(() => {
        this.speed = value;
        this.repo.updateSettings(this.repo.settings.familyName, this.repo.settings.autoSimulate,
          value, this.repo.settings.notifyEnabled);
      })
  }

  build() {
    Column() {
      AppHeader({
        title: '环境仿真',
        subtitle: '模拟真实环境变化，驱动规则自动联动',
        showBack: true,
        badge: this.running ? '仿真运行中' : '已暂停',
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 实时指标
          Column({ space: 10 }) {
            Row() {
              Text('实时环境')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
              Blank()
              Text(this.comfort)
                .fontSize(10)
                .fontColor(AppTheme.ACCENT)
            }
            .width('100%')
            Row({ space: 8 }) {
              this.metric('温度', DateUtil.round1(this.temperature) + '℃', AppTheme.ACCENT)
              this.metric('湿度', this.humidity.toString() + '%', AppTheme.BLUE)
            }
            .width('100%')
            Row({ space: 8 }) {
              this.metric('光照', this.lux.toString() + 'lx', AppTheme.AMBER)
              this.metric('PM2.5', this.pm25.toString(), this.pm25 > 75 ? AppTheme.RED : AppTheme.PURPLE)
            }
            .width('100%')
            Row({ space: 8 }) {
              this.metric('人体存在', this.presence ? '有人' : '无人',
                this.presence ? AppTheme.ACCENT : AppTheme.TEXT_MUTE)
              this.metric('更新时间', DateUtil.timeOf(this.repo.sensor.updatedAt), AppTheme.TEXT_SUB)
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 手动注入
          Column({ space: 8 }) {
            Text('手动注入环境参数')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')

            Row() {
              Text('温度 ' + DateUtil.round1(this.temperature) + '℃')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width(96)
              Slider({ value: this.temperature, min: 12, max: 38, step: 0.2 })
                .layoutWeight(1)
                .selectedColor(AppTheme.ACCENT)
                .trackColor(AppTheme.CARD_ALT)
                .onChange((value: number) => {
                  this.temperature = Math.round(value * 10) / 10;
                  this.dirty = true;
                })
            }
            .width('100%')

            Row() {
              Text('湿度 ' + this.humidity.toString() + '%')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width(96)
              Slider({ value: this.humidity, min: 20, max: 90, step: 1 })
                .layoutWeight(1)
                .selectedColor(AppTheme.BLUE)
                .trackColor(AppTheme.CARD_ALT)
                .onChange((value: number) => {
                  this.humidity = Math.round(value);
                  this.dirty = true;
                })
            }
            .width('100%')

            Row() {
              Text('光照 ' + this.lux.toString() + 'lx')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width(96)
              Slider({ value: this.lux, min: 0, max: 2000, step: 10 })
                .layoutWeight(1)
                .selectedColor(AppTheme.AMBER)
                .trackColor(AppTheme.CARD_ALT)
                .onChange((value: number) => {
                  this.lux = Math.round(value);
                  this.dirty = true;
                })
            }
            .width('100%')

            Row() {
              Text('PM2.5 ' + this.pm25.toString())
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width(96)
              Slider({ value: this.pm25, min: 0, max: 200, step: 1 })
                .layoutWeight(1)
                .selectedColor(AppTheme.PURPLE)
                .trackColor(AppTheme.CARD_ALT)
                .onChange((value: number) => {
                  this.pm25 = Math.round(value);
                  this.dirty = true;
                })
            }
            .width('100%')

            Row() {
              Text('人体存在')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .layoutWeight(1)
              Text(this.presence ? '有人在家' : '无人在家')
                .fontSize(10)
                .fontColor(this.presence ? AppTheme.ACCENT : AppTheme.TEXT_MUTE)
                .margin({ right: 8 })
              PowerSwitch({
                checked: this.presence,
                accent: AppTheme.ACCENT,
                onSwitch: (next: boolean) => {
                  this.presence = next;
                  this.dirty = true;
                }
              })
            }
            .width('100%')

            Text('注入环境并触发规则')
              .fontSize(12)
              .fontColor(AppTheme.BG)
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 10, bottom: 10 })
              .borderRadius(10)
              .backgroundColor(AppTheme.ACCENT)
              .onClick(() => {
                this.applyValues();
              })
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 快捷场景
          Row({ space: 10 }) {
            Text('高温突发')
              .fontSize(11)
              .fontColor(AppTheme.RED)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .padding({ top: 9, bottom: 9 })
              .borderRadius(10)
              .border({ width: 1, color: AppTheme.RED + '55' })
              .onClick(() => {
                SimulatorService.instance.heatWave(this.repo);
                this.dirty = false;
                this.pullSensor();
                promptAction.showToast({ message: '已模拟 31.5℃ 高温', duration: 1500 });
              })
            Text('空气变差')
              .fontSize(11)
              .fontColor(AppTheme.PURPLE)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
              .padding({ top: 9, bottom: 9 })
              .borderRadius(10)
              .border({ width: 1, color: AppTheme.PURPLE + '55' })
              .onClick(() => {
                SimulatorService.instance.dustStorm(this.repo);
                this.dirty = false;
                this.pullSensor();
                promptAction.showToast({ message: '已模拟 PM2.5 = 96', duration: 1500 });
              })
          }
          .width('100%')

          // 自动仿真
          Column({ space: 10 }) {
            Row() {
              Column({ space: 3 }) {
                Text('自动环境仿真')
                  .fontSize(12)
                  .fontColor(AppTheme.TEXT)
                Text('每 3 秒推进一次环境演化')
                  .fontSize(9)
                  .fontColor(AppTheme.TEXT_MUTE)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              PowerSwitch({
                checked: this.running,
                accent: AppTheme.ACCENT,
                onSwitch: (next: boolean) => {
                  if (next) {
                    SimulatorService.instance.start(this.repo);
                  } else {
                    SimulatorService.instance.stop();
                  }
                  this.running = next;
                  this.repo.updateSettings(this.repo.settings.familyName, next, this.speed,
                    this.repo.settings.notifyEnabled);
                }
              })
            }
            .width('100%')
            Row() {
              Text('演化速度')
                .fontSize(11)
                .fontColor(AppTheme.TEXT_SUB)
                .layoutWeight(1)
              this.speedChip(1)
              this.speedChip(2)
              this.speedChip(4)
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 事件流
          Column({ space: 4 }) {
            Row() {
              Text('最新事件')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
              Blank()
              Text('全部 ›')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/LogsPage' });
                })
            }
            .width('100%')
            if (this.logs.length === 0) {
              Text('暂无事件')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
                .width('100%')
            }
            ForEach(this.logs, (entry: LogEntry) => {
              LogRow({
                timeText: DateUtil.timeOf(entry.time),
                levelLabel: entry.levelLabel,
                levelColor: entry.levelColor,
                source: entry.source,
                message: entry.message
              })
            }, (entry: LogEntry) => entry.id)
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })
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
