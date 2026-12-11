import { RecipeDetailPage, RecipeParam } from './RecipeDetail';
import { CategoryPage, CategoryParam } from './Category';
import { SearchPage } from './Search';
import { FavoritesPage } from './Favorites';
import { KitchenPage } from './Kitchen';
import { ArticleDetailPage, ArticleParam } from './ArticleDetail';
import { TimerPage, TimerParam } from './Timer';
import { HomePage } from './Home';
import { AppIcon } from '../components/AppIcon';
import { AppTheme } from '../utils/Theme';
import { AppStore } from '../utils/Store';

@Entry
@Component
struct Index {
  @Provide('navStack') navStack: NavPathStack = new NavPathStack();
  @State currentTab: number = 0;
  @State layoutMode: number = 0;
  @StorageProp('darkMode') dark: boolean = false;
  private tabsController: TabsController = new TabsController();

  switchTab(index: number): void {
    this.currentTab = index;
    this.tabsController.changeIndex(index);
  }

  @Builder
  pageMap(name: string, param: Object) {
    NavDestination() {
      if (name === 'recipe') {
        RecipeDetailPage({ param: param as RecipeParam })
      } else if (name === 'category') {
        CategoryPage({ param: param as CategoryParam })
      } else if (name === 'article') {
        ArticleDetailPage({ param: param as ArticleParam })
      } else if (name === 'timer') {
        TimerPage({ param: param as TimerParam })
      }
    }
    .hideTitleBar(true)
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, icon: string, index: number) {
    Column({ space: 3 }) {
      AppIcon({
        name: icon,
        iconSize: 21,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark),
        filled: index === 2 && this.currentTab === 2
      })
      Text(title)
        .fontSize(10)
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark))
    }
    .layoutWeight(1)
    .height(54)
    .justifyContent(FlexAlign.Center)
    .borderRadius(16)
    .onClick(() => this.switchTab(index))
    .accessibilityText(title)
  }

  @Builder
  sideItem(title: string, icon: string, index: number) {
    Row({ space: 11 }) {
      AppIcon({
        name: icon,
        iconSize: 21,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark),
        filled: index === 2 && this.currentTab === 2
      })
      if (this.layoutMode === 2) {
        Text(title)
          .fontSize(13)
          .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark))
      }
    }
    .width(this.layoutMode === 2 ? 142 : 54)
    .height(48)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentTab === index ? AppTheme.primarySoft(this.dark) : Color.Transparent)
    .borderRadius(15)
    .onClick(() => this.switchTab(index))
    .accessibilityText(title)
  }

  @Builder
  brandBlock(expanded: boolean) {
    Row({ space: 10 }) {
      Stack() {
        Circle({ width: 38, height: 38 }).fill(AppTheme.primary)
        AppIcon({ name: 'pot', iconSize: 21, color: '#FFFFFF' })
      }
      if (expanded) {
        Column({ space: 2 }) {
          Text('今天做点好的')
            .fontSize(15)
            .fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.text(this.dark))
          Text('HOW TO COOK')
            .fontSize(8)
            .letterSpacing(1.5)
            .fontColor(AppTheme.muted(this.dark))
        }.alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
    .justifyContent(expanded ? FlexAlign.Start : FlexAlign.Center)
    .padding({ left: expanded ? 14 : 0, top: 18, bottom: 24 })
  }

  @Builder
  mainTabs() {
    Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
      TabContent() {
        HomePage({
          goSearch: () => this.switchTab(1),
          goKitchen: () => this.switchTab(3)
        })
      }.tabBar('')
      TabContent() {
        SearchPage()
      }.tabBar('')
      TabContent() {
        FavoritesPage({ goSearch: () => this.switchTab(1) })
      }.tabBar('')
      TabContent() {
        KitchenPage()
      }.tabBar('')
    }
    .scrollable(false)
    .barHeight(0)
    .animationDuration(220)
    .onChange((index: number) => { this.currentTab = index; })
    .layoutWeight(1)
    .width('100%')
  }

  build() {
    Navigation(this.navStack) {
      GridRow({
        columns: 12,
        breakpoints: { value: ['600vp', '840vp', '1000vp', '1440vp'], reference: BreakpointsReference.WindowSize }
      }) {
        GridCol({ span: 12 }) {
          Row() {
            if (this.layoutMode > 0) {
              Column({ space: 7 }) {
                this.brandBlock(this.layoutMode === 2)
                this.sideItem('首页', 'home', 0)
                this.sideItem('搜索', 'search', 1)
                this.sideItem('收藏', 'heart', 2)
                this.sideItem('厨房', 'timer', 3)
                Blank()
                Stack() {
                  Circle({ width: 38, height: 38 }).fill(AppTheme.soft(this.dark))
                  AppIcon({
                    name: this.dark ? 'moon' : 'sun',
                    iconSize: 18,
                    color: AppTheme.secondary(this.dark)
                  })
                }
                .margin({ bottom: 18 })
                .onClick(() => AppStore.setDark(!this.dark))
              }
              .width(this.layoutMode === 2 ? 174 : 78)
              .height('100%')
              .alignItems(HorizontalAlign.Center)
              .backgroundColor(AppTheme.surface(this.dark))
              .border({ width: { right: 0.6 }, color: AppTheme.line(this.dark) })
            }

            Column() {
              this.mainTabs()
              if (this.layoutMode === 0) {
                Row() {
                  this.tabItem('首页', 'home', 0)
                  this.tabItem('搜索', 'search', 1)
                  this.tabItem('收藏', 'heart', 2)
                  this.tabItem('厨房', 'timer', 3)
                }
                .width('100%')
                .height(60)
                .padding({ left: 10, right: 10, bottom: 4 })
                .backgroundColor(AppTheme.surface(this.dark))
                .border({ width: { top: 0.6 }, color: AppTheme.line(this.dark) })
              }
            }
            .layoutWeight(1)
            .height('100%')
          }
          .width('100%')
          .height('100%')
        }
      }
      .width('100%').height('100%')
      .onBreakpointChange((breakpoint: string) => {
        if (breakpoint === 'lg' || breakpoint === 'xl' || breakpoint === 'xxl') {
          this.layoutMode = 2;
        } else if (breakpoint === 'sm' || breakpoint === 'md') {
          this.layoutMode = 1;
        } else {
          this.layoutMode = 0;
        }
      })
    }
    .navDestination(this.pageMap)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .hideToolBar(true)
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
