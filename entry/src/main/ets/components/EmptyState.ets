import { AppTheme } from '../common/AppTheme';

/**
 * 空状态占位
 */
@Component
export struct EmptyState {
  @Prop icon: string = '🗂';
  @Prop title: string = '暂无数据';
  @Prop desc: string = '';

  build() {
    Column({ space: 8 }) {
      Text(this.icon)
        .fontSize(34)
      Text(this.title)
        .fontSize(13)
        .fontColor(AppTheme.TEXT_SUB)
      if (this.desc.length > 0) {
        Text(this.desc)
          .fontSize(11)
          .fontColor(AppTheme.TEXT_MUTE)
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .padding({ top: 40, bottom: 40 })
    .alignItems(HorizontalAlign.Center)
  }
}
