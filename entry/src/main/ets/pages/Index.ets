import { RecipeDetailPage, RecipeParam } from './RecipeDetail';
import { CategoryPage, CategoryParam } from './Category';
import { FavoritesPage } from './Favorites';
import { KitchenPage } from './Kitchen';
import { ArticleDetailPage, ArticleParam } from './ArticleDetail';
import { TimerPage, TimerParam } from './Timer';
import { HomePage } from './Home';
import { AppIcon, appIconBox, appIconSize } from '../components/AppIcon';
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
  @StorageProp('darkMode') dark: boolean = false;
  private tabsController: TabsController = new TabsController();

  switchTab(index: number): void {
    if (this.currentTab === index) {
      return;
    }
    animateTo({ duration: 240, curve: Curve.EaseOut }, () => { this.currentTab = index; });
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
    Column({ space: 10 }) {
      AppIcon({
        name: icon,
        iconSize: 24,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark),
        filled: index === 1 && this.currentTab === 1
      })
      Text(title)
        .fontSize(18)
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.muted(this.dark))
        .maxLines(1)
    }
    .width(appIconBox(24, 20))
    .padding({ top: 16, bottom: 14 })
    .justifyContent(FlexAlign.Center)
    .borderRadius(17)
    .scale({ x: this.currentTab === index ? 1.04 : 1, y: this.currentTab === index ? 1.04 : 1 })
    .animation({ duration: 220, curve: Curve.EaseOut })
    .onClick(() => this.switchTab(index))
    .accessibilityText(title)
  }

  @Builder
  sideItem(title: string, icon: string, index: number) {
    Column({ space: 10 }) {
      AppIcon({
        name: icon,
        iconSize: 24,
        color: this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark),
        filled: index === 1 && this.currentTab === 1
      })
      Text(title)
        .fontSize(17)
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentTab === index ? AppTheme.primary : AppTheme.secondary(this.dark))
        .maxLines(1)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 16, bottom: 14 })
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentTab === index ? AppTheme.primarySoft(this.dark) : Color.Transparent)
    .borderRadius(16)
    .onClick(() => this.switchTab(index))
    .accessibilityText(title)
  }

  @Builder
  brandBlock() {
    Column({ space: 14 }) {
      Stack() {
        Circle({ width: appIconBox(29, 32), height: appIconBox(29, 32) }).fill(AppTheme.primary)
        AppIcon({ name: 'pot', iconSize: 29, color: '#FFFFFF' })
      }
      Text('今天做点好的')
        .fontSize(20)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
        .maxLines(1)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 18, bottom: 24 })
  }

  @Builder
  mainTabs() {
    Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
      TabContent() {
        HomePage({ goKitchen: () => this.switchTab(2) })
      }.tabBar('')
      TabContent() {
        FavoritesPage({ goSearch: () => this.switchTab(0) })
      }.tabBar('')
      TabContent() {
        KitchenPage()
      }.tabBar('')
    }
    .scrollable(false)
    .barHeight(0)
    .animationDuration(260)
    .onChange((index: number) => { this.currentTab = index; })
    .layoutWeight(1)
    .width('100%')
  }

  @Builder
  splash() {
    Stack() {
      Column({ space: 18 }) {
        Stack() {
          Circle({ width: appIconBox(56, 100), height: appIconBox(56, 100) }).fill(AppTheme.primarySoft(false))
          Circle({ width: appIconBox(56, 54), height: appIconBox(56, 54) }).fill(AppTheme.primary)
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
            .fontColor('#252821')
        }
        .opacity(this.splashContent ? 1 : 0)
        .translate({ y: this.splashContent ? 0 : 12 })
      }
      .scale({ x: this.splashVisible ? 1 : 1.035, y: this.splashVisible ? 1 : 1.035 })
      .opacity(this.splashVisible ? 1 : 0)
      .animation({ duration: 420, curve: Curve.EaseInOut })
    }
    .width('100%').height('100%')
    .backgroundColor('#F7F4ED')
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
                  Scroll() {
                    Column({ space: 12 }) {
                      this.brandBlock()
                      this.sideItem('首页', 'home', 0)
                      this.sideItem('收藏', 'heart', 1)
                      this.sideItem('厨房', 'timer', 2)
                      Stack() {
                        Circle({ width: appIconBox(25, 28), height: appIconBox(25, 28) }).fill(AppTheme.soft(this.dark))
                        AppIcon({ name: this.dark ? 'moon' : 'sun', iconSize: 25, color: AppTheme.secondary(this.dark) })
                      }
                      .margin({ top: 12, bottom: 18 })
                      .onClick(() => AppStore.setDark(!this.dark))
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Center)
                  }
                  .layoutWeight(1)
                  .scrollBar(BarState.Off)
                  .align(Alignment.Top)
                }
                .width(this.layoutMode === 2 ? appIconSize(24) + 72 : appIconSize(24) + 48)
                .height('100%')
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(AppTheme.surface(this.dark))
                .border({ width: { right: 0.6 }, color: AppTheme.line(this.dark) })
              }

              Column() {
                this.mainTabs()
                if (this.layoutMode === 0) {
                  Scroll() {
                    Row({ space: 8 }) {
                      this.tabItem('首页', 'home', 0)
                      this.tabItem('收藏', 'heart', 1)
                      this.tabItem('厨房', 'timer', 2)
                    }
                    .padding({ left: 14, right: 14, bottom: 5 })
                  }
                  .scrollable(ScrollDirection.Horizontal)
                  .scrollBar(BarState.Off)
                  .width('100%')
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
      setTimeout(() => {
        animateTo({ duration: 480, curve: Curve.EaseOut }, () => {
          this.splashContent = true;
          this.rootVisible = true;
        });
      }, 120);
      setTimeout(() => {
        animateTo({ duration: 380, curve: Curve.EaseInOut }, () => { this.splashVisible = false; });
      }, 1120);
      setTimeout(() => { this.splashRemoved = true; }, 1530);
    })
  }
}
