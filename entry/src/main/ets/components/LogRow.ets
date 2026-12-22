import { AppTheme } from '../common/AppTheme';

/**
 * 事件日志行
 */
@Component
export struct LogRow {
  @Prop timeText: string = '';
  @Prop levelLabel: string = '';
  @Prop levelColor: string = AppTheme.BLUE;
  @Prop source: string = '';
  @Prop message: string = '';

  build() {
    Row({ space: 10 }) {
      Column() {
        Text(this.timeText)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_MUTE)
        Row()
          .width(6)
          .height(6)
          .borderRadius(3)
          .backgroundColor(this.levelColor)
          .margin({ top: 5 })
      }
      .width(46)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 3 }) {
        Row({ space: 6 }) {
          Text(this.levelLabel)
            .fontSize(9)
            .fontColor(this.levelColor)
            .padding({ left: 5, right: 5, top: 1, bottom: 1 })
            .borderRadius(5)
            .backgroundColor(this.levelColor + '22')
          Text(this.source)
            .fontSize(11)
            .fontColor(AppTheme.TEXT)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        Text(this.message)
          .fontSize(10)
          .fontColor(AppTheme.TEXT_SUB)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Top)
  }
}
