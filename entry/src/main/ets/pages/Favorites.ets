import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppMotion } from '../utils/Motion';
import { RecipeDataSource } from '../utils/RecipeDataSource';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { EmptyState, PageHeader } from '../components/Common';
import { RecipeRow } from '../components/RecipeCards';
import { AppIcon } from '../components/AppIcon';

@Component
export struct FavoritesPage {
  @Consume('navStack') navStack: NavPathStack;
  goSearch: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('favorites') @Watch('refresh') favorites: number[] = [];
  @StorageProp('cookedRecipes') @Watch('refresh') cooked: number[] = [];
  @State tab: number = 0;
  @State columns: number = 1;
  private source: RecipeDataSource = new RecipeDataSource([]);

  aboutToAppear(): void {
    this.refresh();
  }

  refresh(): void {
    const ids = this.tab === 0 ? this.favorites : this.cooked;
    this.source.reset(ids);
  }

  resultColumns(): string {
    let template = '1fr';
    for (let i = 1; i < this.columns; i++) {
      template += ' 1fr';
    }
    return template;
  }

  build() {
    Column({ space: 14 }) {
      PageHeader({ eyebrow: 'YOUR RECIPE BOX', title: '我的小食集', subtitle: '收藏想做的味道，也记录每一次认真做饭。', compact: true })

      Row({ space: 10 }) {
        Column({ space: 5 }) {
          Text(String(this.favorites.length)).fontSize(25).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.primary)
          Text('收藏菜谱').fontSize(11).fontColor(AppTheme.secondary(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Column({ space: 5 }) {
          Text(String(this.cooked.length)).fontSize(25).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.sage)
          Text('已经做过').fontSize(11).fontColor(AppTheme.secondary(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Stack() {
          Circle({ width: 54, height: 54 }).fill(this.dark ? '#26332E' : '#E7EEE8')
          AppIcon({ name: 'pot', iconSize: 29, color: AppTheme.sage })
        }
      }
      .width('100%').padding(18)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(20)

      Row({ space: 20 }) {
        this.tabItem('想做', 0)
        this.tabItem('做过', 1)
        Blank()
        if (this.source.totalCount() > 0) {
          Text(`${this.source.totalCount()} 道`).fontSize(11).fontColor(AppTheme.muted(this.dark))
        }
      }.width('100%')

      if (this.source.totalCount() === 0) {
        EmptyState({
          icon: this.tab === 0 ? 'heart' : 'pot',
          title: this.tab === 0 ? '还没有收藏的菜谱' : '还没有完成过菜谱',
          actionText: this.tab === 0 ? '去发现菜谱' : '找一道菜来做',
          onAction: () => this.goSearch()
        })
      } else {
        GridRow({
          columns: 12,
          breakpoints: { value: ['600vp', '840vp', '1200vp'], reference: BreakpointsReference.ComponentSize }
        }) {
          GridCol({ span: 12 }) {
            Grid() {
              LazyForEach(this.source, (id: number) => {
                GridItem() {
                  RecipeRow({
                    recipeId: id,
                    onOpen: (recipeId: number) => AppNavigator.recipe(this.navStack, recipeId)
                  })
                }
              }, (id: number) => `${id}-${this.tab}`)
            }
            .columnsTemplate(this.resultColumns())
            .columnsGap(12)
            .rowsGap(12)
            .width('100%')
            .height('100%')
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
          }
          .height('100%')
        }
        .layoutWeight(1)
        .onBreakpointChange((breakpoint: string) => {
          this.columns = breakpoint === 'lg' || breakpoint === 'xl' || breakpoint === 'xxl'
            ? 3 : breakpoint === 'sm' || breakpoint === 'md' ? 2 : 1;
        })
      }
    }
    .width('100%').height('100%')
    .padding({ left: 18, right: 18, top: 12, bottom: 10 })
    .constraintSize({ maxWidth: 1180 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 7 }) {
      Text(title)
        .fontSize(15)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
      Divider().width(24).strokeWidth(3).color(this.tab === index ? AppTheme.primary : Color.Transparent)
        .borderRadius(2)
    }.onClick(() => {
      if (this.tab === index) {
        return;
      }
      AppMotion.run(this.getUIContext(), AppMotion.springParam(0.28, 0.90), () => { this.tab = index; });
      this.refresh();
    })
  }
}
