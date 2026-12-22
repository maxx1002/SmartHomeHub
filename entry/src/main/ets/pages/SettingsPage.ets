import { promptAction, router } from '@kit.ArkUI';
import { AppConstants } from '../common/AppConstants';
import { AppTheme } from '../common/AppTheme';
import { AppHeader } from '../components/AppHeader';
import { InfoRow } from '../components/InfoRow';
import { PowerSwitch } from '../components/PowerSwitch';
import { HomeRepository } from '../service/HomeRepository';
import { SimulatorService } from '../service/SimulatorService';

/**
 * 设置页：家庭信息、数据管理与关于
 */
@Entry
@Component
struct SettingsPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State familyName: string = '';
  @State autoSimulate: boolean = true;
  @State speed: number = 1;
  @State deviceCount: number = 0;
  @State ruleCount: number = 0;
  @State sceneCount: number = 0;
  @State logCount: number = 0;
  @State savedText: string = '尚未保存';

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
    this.familyName = this.repo.settings.familyName;
    this.autoSimulate = this.repo.settings.autoSimulate;
    this.speed = this.repo.settings.speed;
    this.deviceCount = this.repo.devices.length;
    this.ruleCount = this.repo.rules.length;
    this.sceneCount = this.repo.scenes.length;
    this.logCount = this.repo.logs.length;
  }

  private saveSettings(): void {
    this.repo.updateSettings(this.familyName, this.autoSimulate, this.speed, this.repo.settings.notifyEnabled);
    promptAction.showToast({ message: '设置已保存', duration: 1500 });
  }

  private persistNow(): void {
    this.repo.persistNow().then(() => {
      this.savedText = '已保存 ' + this.logCount.toString() + ' 条日志 · ' + this.deviceCount.toString() + ' 台设备';
      promptAction.showToast({ message: '数据已写入本地存储', duration: 1800 });
    });
  }

  private previewJson(): void {
    const json = this.repo.serialize();
    const head = json.length > 320 ? json.substring(0, 320) + ' ...' : json;
    promptAction.showDialog({
      title: '本地存储内容预览',
      message: head,
      buttons: [
        { text: '关闭', color: AppTheme.ACCENT }
      ]
    });
  }

  private confirmReset(): void {
    promptAction.showDialog({
      title: '重置全部数据',
      message: '将清空设备状态、规则、场景与日志，并恢复默认家庭模板。确认继续吗？',
      buttons: [
        { text: '取消', color: AppTheme.TEXT_SUB },
        { text: '重置', color: AppTheme.RED }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.repo.resetAll().then(() => {
          promptAction.showToast({ message: '数据已重置', duration: 1500 });
          this.sync();
        });
      }
    });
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
        this.repo.updateSettings(this.familyName, this.autoSimulate, value, this.repo.settings.notifyEnabled);
      })
  }

  build() {
    Column() {
      AppHeader({
        title: '设置',
        subtitle: '家庭信息与数据管理',
        showBack: true,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 家庭信息
          Column({ space: 10 }) {
            Text('家庭信息')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')
            Row({ space: 10 }) {
              TextInput({ text: this.familyName, placeholder: '给家起个名字' })
                .layoutWeight(1)
                .height(40)
                .fontSize(13)
                .fontColor(AppTheme.TEXT)
                .placeholderColor(AppTheme.TEXT_MUTE)
                .backgroundColor(AppTheme.CARD_ALT)
                .borderRadius(10)
                .onChange((value: string) => {
                  this.familyName = value;
                })
              Text('保存')
                .fontSize(12)
                .fontColor(AppTheme.BG)
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .borderRadius(10)
                .backgroundColor(AppTheme.ACCENT)
                .onClick(() => {
                  this.saveSettings();
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 仿真设置
          Column({ space: 12 }) {
            Row() {
              Column({ space: 3 }) {
                Text('自动环境仿真')
                  .fontSize(12)
                  .fontColor(AppTheme.TEXT)
                Text('开启后环境数据会持续演化并自动触发规则')
                  .fontSize(9)
                  .fontColor(AppTheme.TEXT_MUTE)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              PowerSwitch({
                checked: this.autoSimulate,
                accent: AppTheme.ACCENT,
                onSwitch: (next: boolean) => {
                  this.autoSimulate = next;
                  if (next) {
                    SimulatorService.instance.start(this.repo);
                  } else {
                    SimulatorService.instance.stop();
                  }
                  this.repo.updateSettings(this.familyName, next, this.speed, this.repo.settings.notifyEnabled);
                }
              })
            }
            .width('100%')
            Divider().color(AppTheme.BORDER)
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

          // 数据管理
          Column({ space: 10 }) {
            Text('数据管理')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
              .width('100%')
            InfoRow({ label: '设备数量', value: this.deviceCount.toString() + ' 台' })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '规则数量', value: this.ruleCount.toString() + ' 条' })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '场景数量', value: this.sceneCount.toString() + ' 个' })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '日志条数', value: this.logCount.toString() + ' 条' })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '存储方式', value: 'Preferences · JSON', valueColor: AppTheme.ACCENT })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '存储键名', value: AppConstants.PREF_KEY_STATE, valueColor: AppTheme.TEXT_SUB })

            Row({ space: 8 }) {
              Text('立即保存')
                .fontSize(11)
                .fontColor(AppTheme.ACCENT)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 9, bottom: 9 })
                .borderRadius(10)
                .border({ width: 1, color: AppTheme.ACCENT + '55' })
                .onClick(() => {
                  this.persistNow();
                })
              Text('预览数据')
                .fontSize(11)
                .fontColor(AppTheme.BLUE)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 9, bottom: 9 })
                .borderRadius(10)
                .border({ width: 1, color: AppTheme.BLUE + '55' })
                .onClick(() => {
                  this.previewJson();
                })
              Text('重置数据')
                .fontSize(11)
                .fontColor(AppTheme.RED)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 9, bottom: 9 })
                .borderRadius(10)
                .border({ width: 1, color: AppTheme.RED + '55' })
                .onClick(() => {
                  this.confirmReset();
                })
            }
            .width('100%')
            .margin({ top: 4 })
            Text(this.savedText)
              .fontSize(9)
              .fontColor(AppTheme.TEXT_MUTE)
              .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          // 关于
          Column({ space: 10 }) {
            Row({ space: 10 }) {
              Text('🏡')
                .fontSize(22)
                .width(46)
                .height(46)
                .textAlign(TextAlign.Center)
                .borderRadius(14)
                .backgroundColor(AppTheme.ACCENT + '22')
              Column({ space: 3 }) {
                Text(AppConstants.APP_NAME)
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppTheme.TEXT)
                Text(AppConstants.APP_SUBTITLE)
                  .fontSize(9)
                  .fontColor(AppTheme.TEXT_MUTE)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('v' + AppConstants.VERSION)
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
            }
            .width('100%')
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '作者', value: AppConstants.AUTHOR + '（' + AppConstants.STUDENT_ID + '）' })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '班级', value: AppConstants.CLASS_NAME })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '课程', value: AppConstants.COURSE })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '指导教师', value: AppConstants.TEACHER })
            Divider().color(AppTheme.BORDER)
            InfoRow({ label: '开发环境', value: 'DevEco Studio 5.0.5 · API 17' })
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
