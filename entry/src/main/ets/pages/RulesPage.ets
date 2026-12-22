import { promptAction, router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppHeader } from '../components/AppHeader';
import { EmptyState } from '../components/EmptyState';
import { RuleCard } from '../components/RuleCard';
import { AutomationRule } from '../model/RuleModels';
import { HomeRepository } from '../service/HomeRepository';
import { RuleFormatter } from '../service/RuleFormatter';

interface RuleParams {
  ruleId: string;
}

/**
 * 规则列表页（规则引擎总览）
 */
@Entry
@Component
struct RulesPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State rules: AutomationRule[] = [];
  @State enabledCount: number = 0;
  @State triggerTotal: number = 0;
  @State lastTriggerText: string = '暂无触发记录';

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
    this.rules = this.repo.rules.map((item: AutomationRule) => AutomationRule.fromDto(item.toDto()));
    this.enabledCount = this.repo.enabledRuleCount;
    this.triggerTotal = this.repo.ruleTriggerTotal;
    let latest = 0;
    for (let i = 0; i < this.repo.rules.length; i++) {
      if (this.repo.rules[i].lastTriggeredAt > latest) {
        latest = this.repo.rules[i].lastTriggeredAt;
      }
    }
    this.lastTriggerText = latest > 0 ? '最近触发 ' + DateUtil.relative(latest, Date.now()) : '暂无触发记录';
  }

  build() {
    Column() {
      AppHeader({
        title: '规则引擎',
        subtitle: this.enabledCount.toString() + ' 条规则启用 · 累计触发 ' + this.triggerTotal.toString() + ' 次',
        showBack: true,
        badge: this.lastTriggerText,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 引擎说明卡
          Column({ space: 8 }) {
            Row({ space: 6 }) {
              Text('⚡')
                .fontSize(13)
              Text('条件判断 → 动作执行')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
              Blank()
              Text('冷却机制已启用')
                .fontSize(9)
                .fontColor(AppTheme.ACCENT)
            }
            .width('100%')
            Text('规则按优先级从高到低依次求值；命中的规则在冷却时间内不会重复触发，避免设备抖动与死循环。')
              .fontSize(10)
              .fontColor(AppTheme.TEXT_SUB)
              .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(AppTheme.RADIUS_CARD)
          .backgroundColor(AppTheme.CARD)
          .border({ width: 1, color: AppTheme.BORDER })

          Row() {
            Text('+ 新建规则')
              .fontSize(12)
              .fontColor(AppTheme.BG)
              .padding({ left: 14, right: 14, top: 8, bottom: 8 })
              .borderRadius(10)
              .backgroundColor(AppTheme.ACCENT)
              .onClick(() => {
                router.pushUrl({ url: 'pages/RuleEditPage' });
              })
            Blank()
            Text('规则可随时启停')
              .fontSize(10)
              .fontColor(AppTheme.TEXT_MUTE)
          }
          .width('100%')

          if (this.rules.length === 0) {
            EmptyState({ icon: '🧩', title: '还没有规则', desc: '新建一条规则，让家开始自己思考' })
          }

          ForEach(this.rules, (rule: AutomationRule) => {
            RuleCard({
              ruleId: rule.id,
              name: rule.name,
              conditionText: RuleFormatter.conditionSummary(rule, this.repo.devices, this.repo.scenes),
              actionText: RuleFormatter.actionSummary(rule, this.repo.devices, this.repo.scenes),
              ruleEnabled: rule.enabled,
              triggerCount: rule.triggerCount,
              priority: rule.priority,
              lastText: rule.lastTriggeredAt > 0 ? DateUtil.relative(rule.lastTriggeredAt, Date.now()) : '尚未触发',
              onToggle: (id: string) => {
                this.repo.toggleRule(id);
                this.sync();
              },
              onEdit: (id: string) => {
                const params: RuleParams = { ruleId: id };
                router.pushUrl({ url: 'pages/RuleEditPage', params: params });
              },
              onRun: (id: string) => {
                const rule = this.repo.findRule(id);
                if (rule !== undefined) {
                  this.repo.runRuleNow(id);
                  promptAction.showToast({ message: '已手动执行「' + rule.name + '」', duration: 1500 });
                  this.sync();
                }
              }
            })
          }, (rule: AutomationRule) => rule.id + rule.enabled.toString() + rule.triggerCount.toString())
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 6, bottom: 24 })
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

