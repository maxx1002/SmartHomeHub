import { AppTheme } from '../common/AppTheme';

/**
 * 场景卡片：一键执行，长按可管理
 */
@Component
export struct SceneCard {
  @Prop sceneId: string = '';
  @Prop name: string = '';
  @Prop icon: string = '🏠';
  @Prop accent: string = AppTheme.ACCENT;
  @Prop actionCount: number = 0;
  @Prop active: boolean = false;
  onRun: (id: string) => void = () => {
  };
  onManage: (id: string) => void = () => {
  };

  build() {
    Column({ space: 8 }) {
      Row() {
        Text(this.icon)
          .fontSize(18)
          .width(34)
          .height(34)
          .textAlign(TextAlign.Center)
          .borderRadius(10)
          .backgroundColor(this.accent + '2E')
        Blank()
        if (this.active) {
          Text('运行中')
            .fontSize(9)
            .fontColor(this.accent)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(6)
            .backgroundColor(this.accent + '22')
        }
      }
      .width('100%')

      Text(this.name)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.TEXT)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Start)

      Text(this.actionCount.toString() + ' 个动作')
        .fontSize(10)
        .fontColor(AppTheme.TEXT_MUTE)
        .width('100%')
        .textAlign(TextAlign.Start)
    }
    .width(132)
    .padding(12)
    .borderRadius(AppTheme.RADIUS_CARD)
    .backgroundColor(AppTheme.CARD)
    .border({ width: 1, color: this.active ? this.accent + '66' : AppTheme.BORDER })
    .onClick(() => {
      this.onRun(this.sceneId);
    })
    .gesture(LongPressGesture({ duration: 500 }).onAction(() => {
      this.onManage(this.sceneId);
    }))
  }
}
