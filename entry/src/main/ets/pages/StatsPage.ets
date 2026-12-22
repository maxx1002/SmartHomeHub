import { router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppHeader } from '../components/AppHeader';
import { Device } from '../model/DeviceModels';
import { AutomationRule } from '../model/RuleModels';
import { HomeRepository } from '../service/HomeRepository';

/**
 * 数据统计页：能耗排行、规则触发排行与在线率
 */
@Entry
@Component
struct StatsPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State energyDevices: Device[] = [];
  @State maxEnergy: number = 1;
  @State ruleList: AutomationRule[] = [];
  @State maxTrigger: number = 1;
  @State onlinePercent: number = 100;
  @State totalEnergy: string = '0';
  @State onlineText: string = '';
  @State roomRows: string[] = [];

  private repo: HomeRepository = HomeRepository.instance;

  aboutToAppear(): void {
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  onDataChanged(): void {
    this.sync();
  }

  sync(): void {
    this.energyDevices = this.repo.energyRanking(5);
    let maxEnergy = 0.01;
    for (let i = 0; i < this.energyDevices.length; i++) {
      if (this.energyDevices[i].todayKwh > maxEnergy) {
        maxEnergy = this.energyDevices[i].todayKwh;
      }
    }
    this.maxEnergy = maxEnergy;
    this.ruleList = this.repo.ruleRanking(5);
    let maxTrigger = 1;
    for (let i = 0; i < this.ruleList.length; i++) {
      if (this.ruleList[i].triggerCount > maxTrigger) {
        maxTrigger = this.ruleList[i].triggerCount;
      }
    }
    this.maxTrigger = maxTrigger;
    const total = this.repo.devices.length;
    this.onlinePercent = total > 0 ? Math.round(this.repo.onlineCount * 100 / total) : 100;
    this.onlineText = this.repo.onlineCount.toString() + ' / ' + total.toString() + ' 台在线';
    this.totalEnergy = DateUtil.round2(this.repo.totalEnergy);
  }

  build() {
    Column() {
      AppHeader({
        title: '数据统计',
        subtitle: '今日能耗与联动分析',
        showBack: true,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 概览
          Row({ space: 10 }) {
            Column({ space: 4 }) {
              Text('今日总能耗')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
              Text(this.totalEnergy + ' kWh')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.AMBER)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .padding(14)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.CARD)
            .border({ width: 1, color: AppTheme.BORDER })

            Column({ space: 4 }) {
              Text('设备在线率')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
              Text(this.onlinePercent.toString() + '%')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.ACCENT)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .padding(14)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.CARD)
            .border({ width: 1, color: AppTheme.BORDER })
          }
          .width('100%')

          // 能耗排行
          Column({ space: 12 }) {
            Row() {
              Text('能耗排行 TOP5')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
              Blank()
              Text(this.onlineText)
                .fontSize(9)
                .fontColor(AppTheme.TEXT_MUTE)
            }
            .width('100%')

            ForEach(this.energyDevices, (device: Device) => {
              Column({ space: 6 }) {
                Row({ space: 6 }) {
                  Text(device.iconText)
                    .fontSize(12)
                  Text(device.name)
                    .fontSize(11)
                    .fontColor(AppTheme.TEXT)
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(DateUtil.round2(device.todayKwh) + ' kWh')
                    .fontSize(10)
                    .fontColor(device.accentColor)
                }
                .width('100%')
                Progress({
                  value: device.todayKwh,
                  total: this.maxEnergy,
                  type: ProgressType.Linear
                })
                  .width('100%')
                  .height(6)
                  .color(device.accentColor)
                  .backgroundColor(AppTheme.CARD_ALT)
                  .borderRadius(3)
              }
              .width('100%')
            }, (device: Device) => device.id + DateUtil.round2(device.todayKwh))
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 规则排行
          Column({ space: 12 }) {
            Text('规则触发排行 TOP5')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')

            ForEach(this.ruleList, (rule: AutomationRule, index: number) => {
              Row({ space: 8 }) {
                Text((index + 1).toString())
                  .fontSize(9)
                  .fontColor(index === 0 ? AppTheme.BG : AppTheme.TEXT_SUB)
                  .width(18)
                  .height(18)
                  .textAlign(TextAlign.Center)
                  .borderRadius(9)
                  .backgroundColor(index === 0 ? AppTheme.ACCENT : AppTheme.CARD_ALT)
                Text(rule.name)
                  .fontSize(11)
                  .fontColor(rule.enabled ? AppTheme.TEXT : AppTheme.TEXT_MUTE)
                  .layoutWeight(1)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(rule.triggerCount.toString() + ' 次')
                  .fontSize(10)
                  .fontColor(AppTheme.BLUE)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              Progress({
                value: rule.triggerCount,
                total: this.maxTrigger,
                type: ProgressType.Linear
              })
                .width('100%')
                .height(4)
                .color(AppTheme.BLUE)
                .backgroundColor(AppTheme.CARD_ALT)
                .borderRadius(2)
            }, (rule: AutomationRule) => rule.id + rule.triggerCount.toString())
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
