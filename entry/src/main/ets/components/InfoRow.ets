import { AppTheme } from '../common/AppTheme';

/**
 * 详情页信息行
 */
@Component
export struct InfoRow {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop valueColor: string = AppTheme.TEXT;

  build() {
    Row() {
      Text(this.label)
        .fontSize(12)
        .fontColor(AppTheme.TEXT_MUTE)
        .layoutWeight(1)
      Text(this.value)
        .fontSize(12)
        .fontColor(this.valueColor)
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .padding({ top: 9, bottom: 9 })
  }
}
