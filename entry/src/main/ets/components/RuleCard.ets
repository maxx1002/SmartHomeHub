import { AppTheme } from '../common/AppTheme';
import { PowerSwitch } from './PowerSwitch';

/**
 * 规则卡片：条件 → 动作的可读摘要 + 启用开关 + 操作菜单
 */
@Component
export struct RuleCard {
  @Prop ruleId: string = '';
  @Prop name: string = '';
  @Prop conditionText: string = '';
  @Prop actionText: string = '';
  @Prop ruleEnabled: boolean = true;
  @Prop triggerCount: number = 0;
  @Prop lastText: string = '尚未触发';
  @Prop priority: number = 5;
  onToggle: (id: string) => void = () => {
  };
  onEdit: (id: string) => void = () => {
  };
  onRun: (id: string) => void = () => {
  };

  build() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Text('⚡')
          .fontSize(13)
          .width(28)
          .height(28)
          .textAlign(TextAlign.Center)
          .borderRadius(8)
          .backgroundColor('#173A33')
        Text(this.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.ruleEnabled ? AppTheme.TEXT : AppTheme.TEXT_MUTE)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        PowerSwitch({
          checked: this.ruleEnabled,
          accent: AppTheme.ACCENT,
          onSwitch: () => {
            this.onToggle(this.ruleId);
          }
        })
      }
      .width('100%')

      Row({ space: 6 }) {
        Text('当')
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTE)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(6)
          .backgroundColor(AppTheme.CARD_ALT)
        Text(this.conditionText)
          .fontSize(11)
          .fontColor(AppTheme.TEXT_SUB)
          .layoutWeight(1)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Row({ space: 6 }) {
        Text('则')
          .fontSize(10)
          .fontColor(AppTheme.ACCENT)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(6)
          .backgroundColor('#173A33')
        Text(this.actionText)
          .fontSize(11)
          .fontColor(AppTheme.TEXT_SUB)
          .layoutWeight(1)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Row() {
        Text('触发 ' + this.triggerCount.toString() + ' 次 · ' + this.lastText)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTE)
          .layoutWeight(1)
        Text('执行')
          .fontSize(10)
          .fontColor(AppTheme.BLUE)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
          .border({ width: 1, color: AppTheme.BLUE + '55' })
          .onClick(() => {
            this.onRun(this.ruleId);
          })
        Text('编辑')
          .fontSize(10)
          .fontColor(AppTheme.TEXT_SUB)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
          .border({ width: 1, color: AppTheme.BORDER })
          .margin({ left: 6 })
          .onClick(() => {
            this.onEdit(this.ruleId);
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(14)
    .borderRadius(AppTheme.RADIUS_CARD)
    .backgroundColor(AppTheme.CARD)
    .border({ width: 1, color: this.ruleEnabled ? AppTheme.ACCENT + '33' : AppTheme.BORDER })
    .opacity(this.ruleEnabled ? 1 : 0.72)
  }
}
