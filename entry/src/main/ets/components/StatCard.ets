import { AppTheme } from '../common/AppTheme';

/**
 * 指标卡：数值 + 单位 + 说明
 */
@Component
export struct StatCard {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop unit: string = '';
  @Prop accent: string = AppTheme.ACCENT;
  @Prop hint: string = '';

  build() {
    Column({ space: 4 }) {
      Text(this.label)
        .fontSize(10)
        .fontColor(AppTheme.TEXT_MUTE)
        .width('100%')
      Row({ space: 2 }) {
        Text(this.value)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.accent)
        Text(this.unit)
          .fontSize(10)
          .fontColor(this.accent)
          .margin({ bottom: 3 })
      }
      .alignItems(VerticalAlign.Bottom)
      if (this.hint.length > 0) {
        Text(this.hint)
          .fontSize(9)
          .fontColor(AppTheme.TEXT_MUTE)
          .width('100%')
      }
    }
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .borderRadius(AppTheme.RADIUS_SMALL)
    .backgroundColor(AppTheme.CARD)
    .border({ width: 1, color: AppTheme.BORDER })
    .layoutWeight(1)
  }
}
