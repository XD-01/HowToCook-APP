import { RecipeDetailPage, RecipeParam } from './RecipeDetail';
import { CategoryPage, CategoryParam } from './Category';
import { FavoritesPage } from './Favorites';
import { KitchenPage } from './Kitchen';
import { ArticleDetailPage, ArticleParam } from './ArticleDetail';
import { TimerPage, TimerParam } from './Timer';
import { HomePage } from './Home';
import { AppIcon } from '../components/AppIcon';
import { AppMotion } from '../utils/Motion';
import { AppTheme } from '../utils/Theme';
import { AppStore } from '../utils/Store';

@Entry
@Component
struct Index {
  @Provide('navStack') navStack: NavPathStack = new NavPathStack();
  @State currentTab: number = 0;
  @State layoutMode: number = 0;
  @State splashVisible: boolean = true;
  @State splashRemoved: boolean = false;
  @State splashContent: boolean = false;
  @State rootVisible: boolean = false;
  @State kitchenTab: number = 0;
  @StorageProp('darkMode') dark: boolean = false;
  private tabsController: TabsController = new TabsController();
  private splashTimers: number[] = [];

  aboutToDisappear(): void {
    this.clearSplashTimers();
  }

  private clearSplashTimers(): void {
    for (let i = 0; i < this.splashTimers.length; i++) {
      clearTimeout(this.splashTimers[i]);
    }
    this.splashTimers = [];
  }

  switchTab(index: number): void {
    if (this.currentTab === index) {
      return;
    }
    AppMotion.run(this.getUIContext(), AppMotion.springParam(0.28, 0.90), () => {
      this.currentTab = index;
    });
    this.tabsController.changeIndex(index);
  }

  openKitchen(tab: number): void {
    this.kitchenTab = tab;
    this.switchTab(2);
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
    Column({ space: 4 }) {
      AppIcon({
        name: icon,
        iconSize: 24,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark),
        filled: index === 1 && this.currentTab === 1
      })
      Text(title)
        .fontSize(11)
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark))
    }
    .layoutWeight(1)
    .height(58)
    .justifyContent(FlexAlign.Center)
    .borderRadius(17)
    .scale({ x: this.currentTab === index ? 1.05 : 1, y: this.currentTab === index ? 1.05 : 1 })
    .onClick(() => this.switchTab(index))
    .accessibilityText(title)
  }

  @Builder
  sideItem(title: string, icon: string, index: number) {
    Row({ space: 12 }) {
      AppIcon({
        name: icon,
        iconSize: 24,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark),
        filled: index === 1 && this.currentTab === 1
      })
      if (this.layoutMode === 2) {
        Text(title)
          .fontSize(14)
          .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark))
      }
    }
    .width(this.layoutMode === 2 ? 148 : 58)
    .height(52)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentTab === index ? AppTheme.primarySoft(this.dark) : Color.Transparent)
    .borderRadius(16)
    .onClick(() => this.switchTab(index))
    .accessibilityText(title)
  }

  @Builder
  brandBlock(expanded: boolean) {
    Row({ space: 11 }) {
      Stack() {
        Circle({ width: 50, height: 50 }).fill(AppTheme.primary)
        AppIcon({ name: 'pot', iconSize: 29, color: '#FFFFFF' })
      }
      if (expanded) {
        Column({ space: 3 }) {
          Text('今天做点好的')
            .fontSize(16)
            .fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.text(this.dark))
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
        HomePage({ goKitchen: (tab: number): void => this.openKitchen(tab) })
      }.tabBar('')
      TabContent() {
        FavoritesPage({ goSearch: () => this.switchTab(0) })
      }.tabBar('')
      TabContent() {
        KitchenPage({ tab: this.$kitchenTab })
      }.tabBar('')
    }
    .scrollable(false)
    .barHeight(0)
    .animationDuration(240)
    .onChange((index: number) => {
      if (this.currentTab !== index) {
        AppMotion.run(this.getUIContext(), AppMotion.springParam(0.28, 0.90), () => {
          this.currentTab = index;
        });
      }
    })
    .layoutWeight(1)
    .width('100%')
  }

  @Builder
  splash() {
    Stack() {
      Column({ space: 18 }) {
        Stack() {
          Circle({ width: 126, height: 126 }).fill(AppTheme.primarySoft(this.dark))
          Circle({ width: 98, height: 98 }).fill(AppTheme.primary)
          AppIcon({ name: 'pot', iconSize: 56, color: '#FFFFFF' })
            .translate({ y: this.splashContent ? 0 : 8 })
        }
        .scale({ x: this.splashContent ? 1 : 0.78, y: this.splashContent ? 1 : 0.78 })
        .opacity(this.splashContent ? 1 : 0)

        Column({ space: 8 }) {
          Text('今天做点好的')
            .fontSize(30)
            .fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.text(this.dark))
        }
        .opacity(this.splashContent ? 1 : 0)
        .translate({ y: this.splashContent ? 0 : 12 })
      }
      .scale({ x: this.splashVisible ? 1 : 1.03, y: this.splashVisible ? 1 : 1.03 })
      .opacity(this.splashVisible ? 1 : 0)
    }
    .width('100%').height('100%')
    .backgroundColor(AppTheme.bg(this.dark))
    .opacity(this.splashVisible ? 1 : 0)
    .hitTestBehavior(this.splashVisible ? HitTestMode.Default : HitTestMode.None)
    .zIndex(99)
  }

  build() {
    Stack() {
      Navigation(this.navStack) {
        GridRow({
          columns: 12,
          breakpoints: { value: ['600vp', '840vp', '1000vp', '1440vp'], reference: BreakpointsReference.WindowSize }
        }) {
          GridCol({ span: 12 }) {
            Row() {
              if (this.layoutMode > 0) {
                Column({ space: 8 }) {
                  this.brandBlock(this.layoutMode === 2)
                  this.sideItem('首页', 'home', 0)
                  this.sideItem('收藏', 'heart', 1)
                  this.sideItem('厨房', 'timer', 2)
                  Blank()
                  Stack() {
                    Circle({ width: 48, height: 48 }).fill(AppTheme.soft(this.dark))
                    AppIcon({ name: this.dark ? 'moon' : 'sun', iconSize: 25, color: AppTheme.secondary(this.dark) })
                  }
                  .margin({ bottom: 18 })
                  .onClick(() => {
                    AppMotion.run(this.getUIContext(), AppMotion.easeParam(240), () => {
                      AppStore.setDark(!this.dark);
                    });
                  })
                  .accessibilityText(this.dark ? '切换到浅色模式' : '切换到深色模式')
                }
                .width(this.layoutMode === 2 ? 180 : 82)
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
                    this.tabItem('收藏', 'heart', 1)
                    this.tabItem('厨房', 'timer', 2)
                  }
                  .width('100%')
                  .height(64)
                  .padding({ left: 14, right: 14, bottom: 5 })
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
      .opacity(this.rootVisible ? 1 : 0)

      if (!this.splashRemoved) {
        this.splash()
      }
    }
    .width('100%').height('100%')
    .backgroundColor(AppTheme.bg(this.dark))
    .onAppear(() => {
      this.clearSplashTimers();
      this.splashTimers.push(setTimeout(() => {
        AppMotion.run(this.getUIContext(), AppMotion.springParam(0.40, 0.86), () => {
          this.splashContent = true;
          this.rootVisible = true;
        });
      }, 60));
      this.splashTimers.push(setTimeout(() => {
        AppMotion.run(this.getUIContext(), AppMotion.easeParam(280), () => {
          this.splashVisible = false;
        });
      }, 820));
      this.splashTimers.push(setTimeout(() => {
        this.splashRemoved = true;
      }, 1120));
    })
  }
}
