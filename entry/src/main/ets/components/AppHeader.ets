import { AppTheme } from '../common/AppTheme';

/**
 * 统一页面头部：标题 + 副标题 + 可选返回键
 */
@Component
export struct AppHeader {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop showBack: boolean = false;
  @Prop badge: string = '';
  onBack: () => void = () => {
  };

  build() {
    Row({ space: 12 }) {
      if (this.showBack) {
        Text('‹')
          .fontSize(24)
          .fontColor(AppTheme.TEXT)
          .width(38)
          .height(38)
          .textAlign(TextAlign.Center)
          .borderRadius(19)
          .backgroundColor(AppTheme.CARD)
          .onClick(() => {
            this.onBack();
          })
      }
      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT)
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(12)
            .fontColor(AppTheme.TEXT_SUB)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.badge.length > 0) {
        Text(this.badge)
          .fontSize(11)
          .fontColor(AppTheme.ACCENT)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(10)
          .backgroundColor('#173A33')
      }
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 14, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }
}
