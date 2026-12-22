import { promptAction, router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppHeader } from '../components/AppHeader';
import { EmptyState } from '../components/EmptyState';
import { LogRow } from '../components/LogRow';
import { LogEntry, LogLevel } from '../model/LogModels';
import { HomeRepository } from '../service/HomeRepository';

/**
 * 事件日志页：按类型筛选、清空
 */
@Entry
@Component
struct LogsPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State filter: string = 'ALL';
  @State rows: LogEntry[] = [];
  @State totalLabel: string = '';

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
    const all = this.repo.logs;
    if (this.filter === 'ALL') {
      this.rows = all.slice(0, 80);
    } else {
      this.rows = all.filter((entry: LogEntry) => entry.level.toString() === this.filter).slice(0, 80);
    }
    this.totalLabel = all.length.toString() + ' 条记录';
  }

  private setFilter(value: string): void {
    this.filter = value;
    this.sync();
  }

  private confirmClear(): void {
    promptAction.showDialog({
      title: '清空日志',
      message: '确认清空全部事件日志吗？该操作不可撤销。',
      buttons: [
        { text: '取消', color: AppTheme.TEXT_SUB },
        { text: '清空', color: AppTheme.RED }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.repo.clearLogs();
        this.sync();
      }
    });
  }

  @Builder
  filterChip(value: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.filter === value ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(10)
      .backgroundColor(this.filter === value ? AppTheme.ACCENT : AppTheme.CARD)
      .border({ width: 1, color: this.filter === value ? AppTheme.ACCENT : AppTheme.BORDER })
      .margin({ right: 8 })
      .onClick(() => {
        this.setFilter(value);
      })
  }

  build() {
    Column() {
      AppHeader({
        title: '事件日志',
        subtitle: this.totalLabel,
        showBack: true,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Row({ space: 4 }) {
          this.filterChip('ALL', '全部')
          this.filterChip(LogLevel.DEVICE.toString(), '设备')
          this.filterChip(LogLevel.RULE.toString(), '规则')
          this.filterChip(LogLevel.SCENE.toString(), '场景')
          this.filterChip(LogLevel.SYSTEM.toString(), '系统')
        }
        .padding({ left: 18, right: 18, top: 4, bottom: 4 })
        .width('100%')
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      Row() {
        Text('按时间倒序展示最近 80 条')
          .fontSize(9)
          .fontColor(AppTheme.TEXT_MUTE)
          .layoutWeight(1)
        Text('清空日志')
          .fontSize(10)
          .fontColor(AppTheme.RED)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .borderRadius(8)
          .border({ width: 1, color: AppTheme.RED + '55' })
          .onClick(() => {
            this.confirmClear();
          })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 8, bottom: 4 })

      Scroll() {
        Column() {
          if (this.rows.length === 0) {
            EmptyState({ icon: '📜', title: '暂无日志', desc: '操作设备或触发规则后，这里会出现事件记录' })
          }
          ForEach(this.rows, (entry: LogEntry) => {
            Column() {
              LogRow({
                timeText: DateUtil.timeOf(entry.time),
                levelLabel: entry.levelLabel,
                levelColor: entry.levelColor,
                source: entry.source,
                message: entry.message
              })
              Divider().color(AppTheme.BORDER)
            }
            .width('100%')
          }, (entry: LogEntry) => entry.id)
        }
        .width('100%')
        .padding({ left: 18, right: 18, bottom: 24 })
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
