import { AppTheme } from '../common/AppTheme';

/**
 * 带数值反馈的滑杆（亮度、色温、温度、开合度等）
 */
@Component
export struct ValueSlider {
  @Prop label: string = '';
  @Prop value: number = 0;
  @Prop min: number = 0;
  @Prop max: number = 100;
  @Prop step: number = 1;
  @Prop unit: string = '';
  @Prop accent: string = AppTheme.ACCENT;
  @Prop customText: string = '';
  onValue: (value: number) => void = () => {
  };
  onFinish: (value: number) => void = () => {
  };

  build() {
    Column({ space: 4 }) {
      Row() {
        Text(this.label)
          .fontSize(12)
          .fontColor(AppTheme.TEXT_SUB)
          .layoutWeight(1)
        Text(this.customText.length > 0 ? this.customText : (this.value.toString() + this.unit))
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.accent)
      }
      .width('100%')

      Slider({
        value: this.value,
        min: this.min,
        max: this.max,
        step: this.step,
        style: SliderStyle.OutSet
      })
        .width('100%')
        .blockColor('#FFFFFF')
        .trackColor(AppTheme.CARD_ALT)
        .selectedColor(this.accent)
        .trackThickness(4)
        .onChange((value: number, mode: SliderChangeMode) => {
          this.onValue(value);
          if (mode === SliderChangeMode.End) {
            this.onFinish(value);
          }
        })
    }
    .width('100%')
  }
}
