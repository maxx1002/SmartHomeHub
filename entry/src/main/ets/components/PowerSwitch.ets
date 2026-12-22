import { AppTheme } from '../common/AppTheme';

/**
 * 自定义开关组件：轨道 + 滑块，支持禁用态
 */
@Component
export struct PowerSwitch {
  @Prop checked: boolean = false;
  @Prop accent: string = AppTheme.ACCENT;
  @Prop interactive: boolean = true;
  onSwitch: (next: boolean) => void = () => {
  };

  build() {
    Stack({ alignContent: Alignment.Start }) {
      Row()
        .width(46)
        .height(26)
        .borderRadius(13)
        .backgroundColor(this.checked ? this.accent : '#28344F')
      Row()
        .width(22)
        .height(22)
        .borderRadius(11)
        .backgroundColor('#FFFFFF')
        .margin({ left: this.checked ? 22 : 2 })
    }
    .width(46)
    .height(26)
    .opacity(this.interactive ? 1 : 0.35)
    .onClick(() => {
      if (this.interactive) {
        this.onSwitch(!this.checked);
      }
    })
  }
}
