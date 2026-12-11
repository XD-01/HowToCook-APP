import { CATEGORIES, RECIPES, ARTICLES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, TipArticle } from '../models/Models';
import { Format } from '../utils/Format';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppStore } from '../utils/Store';
import { RecipeDataSource } from '../utils/RecipeDataSource';
import { LengthMetrics } from '@kit.ArkUI';
import { AppIcon } from '../components/AppIcon';
import { SectionTitle, PageHeader, CategoryMark, EmptyState } from '../components/Common';
import { HeroRecipeCard, RecipeCard, RecipeRow } from '../components/RecipeCards';

@Component
export struct HomePage {
  @Consume('navStack') navStack: NavPathStack;
  goKitchen: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('recentSearches') recent: string[] = [];
  @State reveal: boolean = false;
  @State heroVisible: boolean = true;
  @State heroStacked: boolean = true;
  @State recommendationId: number = 1;
  @State pickIds: number[] = [];
  @State periodLabel: string = '今日灵感';
  @State query: string = '';
  @State searchFocused: boolean = false;
  @State searchActive: boolean = false;
  @State resultCount: number = 0;
  @State columns: number = 1;
  @State resultReveal: boolean = false;
  @State toolPressed: string = '';
  private source: RecipeDataSource = new RecipeDataSource([]);
  private searchSeq: number = 0;
  private periodTimer: number = -1;
  private shownPeriod: number = -1;
  private readonly suggestions: string[] = ['番茄鸡蛋', '牛肉', '土豆', '空气炸锅', '豆腐', '汤'];

  aboutToAppear(): void {
    this.rollRecommendations(false);
    this.periodTimer = setInterval(() => {
      const period = this.currentPeriod();
      if (period !== this.shownPeriod) {
        this.rollRecommendations(true);
      }
    }, 60000);
  }

  aboutToDisappear(): void {
    if (this.periodTimer >= 0) {
      clearInterval(this.periodTimer);
      this.periodTimer = -1;
    }
  }

  greeting(): string {
    const hour = new Date().getHours();
    if (hour < 6) {
      return '夜深了，也别亏待自己';
    }
    if (hour < 11) {
      return '早上好，好好吃一顿';
    }
    if (hour < 14) {
      return '中午了，今天吃点什么';
    }
    if (hour < 17) {
      return '下午好，准备一点甜';
    }
    if (hour < 21) {
      return '晚饭时间，给生活添点烟火';
    }
    return '夜宵时间，简单暖一碗';
  }

  currentPeriod(): number {
    const hour = new Date().getHours();
    if (hour >= 5 && hour < 10) {
      return 0;
    }
    if (hour >= 10 && hour < 14) {
      return 1;
    }
    if (hour >= 14 && hour < 17) {
      return 2;
    }
    if (hour >= 17 && hour < 21) {
      return 3;
    }
    return 4;
  }

  periodName(period: number): string {
    if (period === 0) {
      return '早餐';
    }
    if (period === 1) {
      return '午餐';
    }
    if (period === 2) {
      return '下午茶';
    }
    if (period === 3) {
      return '晚餐';
    }
    return '夜宵';
  }

  mealPool(period: number): Recipe[] {
    let categories: string[] = ['meat_dish', 'vegetable_dish', 'aquatic', 'staple', 'soup', 'semi-finished'];
    if (period === 0) {
      categories = ['breakfast', 'staple', 'dessert', 'drink'];
    } else if (period === 2) {
      categories = ['dessert', 'drink', 'breakfast', 'staple'];
    } else if (period === 4) {
      categories = ['staple', 'soup', 'semi-finished', 'dessert'];
    } else if (period === 3) {
      categories = ['vegetable_dish', 'meat_dish', 'aquatic', 'soup', 'staple'];
    }
    let pool = RECIPES.filter((recipe: Recipe) => categories.includes(recipe.category));
    const quick = pool.filter((recipe: Recipe) => recipe.minutes === 0 || recipe.minutes <= (period === 0 ? 40 : 75));
    if (quick.length >= 8) {
      pool = quick;
    }
    return pool.length >= 6 ? pool : RECIPES;
  }

  randomIds(pool: Recipe[], count: number, exclude: number): number[] {
    const candidates = pool.map((recipe: Recipe) => recipe.id).filter((id: number) => id !== exclude);
    const result: number[] = [];
    while (candidates.length > 0 && result.length < count) {
      const index = Math.floor(Math.random() * candidates.length);
      result.push(candidates[index]);
      candidates.splice(index, 1);
    }
    return result;
  }

  rollRecommendations(animate: boolean): void {
    const period = this.currentPeriod();
    this.shownPeriod = period;
    this.periodLabel = this.periodName(period);
    const pool = this.mealPool(period);
    const ids = this.randomIds(pool, 7, this.recommendationId);
    if (ids.length === 0) {
      return;
    }
    const apply = () => {
      this.recommendationId = ids[0];
      this.pickIds = ids.slice(1);
      if (animate) {
        animateTo({ duration: 260, curve: Curve.EaseOut }, () => { this.heroVisible = true; });
      } else {
        this.heroVisible = true;
      }
    };
    if (animate) {
      animateTo({ duration: 140, curve: Curve.EaseIn }, () => { this.heroVisible = false; });
      setTimeout(apply, 150);
    } else {
      apply();
    }
  }

  openRecipe(id: number): void {
    if (this.query.trim().length > 0) {
      AppStore.addRecentSearch(this.query);
    }
    AppNavigator.recipe(this.navStack, id);
  }

  openCategory(key: string, title: string): void {
    AppNavigator.category(this.navStack, key, title);
  }

  search(value: string): void {
    this.query = value;
    this.searchSeq += 1;
    const seq = this.searchSeq;
    this.resultReveal = false;
    const terms = value.trim().toLowerCase().split(/\s+/).filter((term: string) => term.length > 0);
    if (terms.length === 0) {
      this.source.reset([]);
      this.resultCount = 0;
      this.resultReveal = false;
      return;
    }
    const matched = RECIPES.filter((recipe: Recipe) => terms.every((term: string) => recipe.search.includes(term)));
    matched.sort((a: Recipe, b: Recipe) => {
      const aName = a.name.toLowerCase().includes(terms[0]) ? 0 : 1;
      const bName = b.name.toLowerCase().includes(terms[0]) ? 0 : 1;
      if (aName !== bName) {
        return aName - bName;
      }
      return b.featured === a.featured ? b.id - a.id : (b.featured ? 1 : -1);
    });
    this.resultCount = matched.length;
    this.source.reset(matched.map((recipe: Recipe) => recipe.id));
    setTimeout(() => {
      if (seq === this.searchSeq) {
        animateTo({ duration: 280, curve: Curve.EaseOut }, () => { this.resultReveal = true; });
      }
    }, 50);
  }

  clearSearch(exit: boolean = false): void {
    this.searchSeq += 1;
    animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
      this.query = '';
      this.resultReveal = false;
      if (exit) {
        this.searchFocused = false;
        this.searchActive = false;
      }
    });
    this.source.reset([]);
    this.resultCount = 0;
  }

  resultColumns(): string {
    let template = '1fr';
    for (let i = 1; i < this.columns; i++) {
      template += ' 1fr';
    }
    return template;
  }

  countCategory(key: string): number {
    return RECIPES.filter((item: Recipe) => item.category === key).length;
  }

  randomRecipe(): void {
    const pool = this.mealPool(this.currentPeriod());
    const ids = this.randomIds(pool, 1, this.recommendationId);
    if (ids.length > 0) {
      this.openRecipe(ids[0]);
    }
  }

  @Builder
  searchBar() {
    Row({ space: 11 }) {
      AppIcon({ name: 'search', iconSize: 23, color: this.searchFocused ? AppTheme.primary : AppTheme.secondary(this.dark) })
      TextInput({ text: this.query, placeholder: '搜索菜名、食材或步骤' })
        .layoutWeight(1)
        .backgroundColor(Color.Transparent)
        .fontSize(15)
        .fontColor(AppTheme.text(this.dark))
        .placeholderColor(AppTheme.muted(this.dark))
        .caretColor(AppTheme.primary)
        .enterKeyType(EnterKeyType.Search)
        .onFocus(() => {
          animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
            this.searchFocused = true;
            this.searchActive = true;
          });
        })
        .onBlur(() => { this.searchFocused = false; })
        .onChange((value: string) => this.search(value))
        .onSubmit(() => AppStore.addRecentSearch(this.query))
      if (this.query.length > 0) {
        Stack() {
          Circle({ width: 36, height: 36 }).fill(AppTheme.soft(this.dark))
          AppIcon({ name: 'close', iconSize: 19, color: AppTheme.secondary(this.dark) })
        }
        .onClick(() => this.clearSearch(false))
        .accessibilityText('清空搜索')
      } else if (this.searchActive) {
        Text('取消').fontSize(12).fontColor(AppTheme.secondary(this.dark))
          .padding({ left: 9, right: 7, top: 7, bottom: 7 })
          .onClick(() => this.clearSearch(true))
      } else {
        Text('搜索').fontSize(12).fontColor(AppTheme.primary)
          .padding({ left: 11, right: 11, top: 7, bottom: 7 })
          .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(15)
      }
    }
    .width('100%')
    .height(54)
    .padding({ left: 15, right: 11 })
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(18)
    .border({ width: this.searchFocused ? 1.3 : 0.7, color: this.searchFocused ? AppTheme.primary : AppTheme.line(this.dark) })
    .shadow({ radius: this.searchFocused ? 16 : 0, color: AppTheme.alpha(AppTheme.primary, 0.10), offsetY: 5 })
    .animation({ duration: 220, curve: Curve.EaseOut })
  }

  @Builder
  quickTool(title: string, subtitle: string, icon: string, sage: boolean, onTap: () => void) {
    Column({ space: 7 }) {
      Row() {
        Stack() {
          Circle({ width: 48, height: 48 })
            .fill(sage ? AppTheme.sageSoft(this.dark) : AppTheme.surface(this.dark))
          AppIcon({ name: icon, iconSize: 27, color: sage ? AppTheme.sage : AppTheme.primary })
        }
        Blank()
        AppIcon({ name: 'arrowRight', iconSize: 21, color: AppTheme.muted(this.dark) })
      }.width('100%')
      Blank()
      Text(title).fontSize(15).fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.text(this.dark)).maxLines(1)
      Text(subtitle).fontSize(10).fontColor(AppTheme.secondary(this.dark)).maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .layoutWeight(this.heroStacked ? 1 : 0)
    .width('100%')
    .height(this.heroStacked ? 102 : 143)
    .padding(14)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(sage ? AppTheme.sageSoft(this.dark) : AppTheme.primarySoft(this.dark))
    .borderRadius(19)
    .scale({ x: this.toolPressed === icon ? 0.965 : 1, y: this.toolPressed === icon ? 0.965 : 1 })
    .animation({ duration: 180, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.toolPressed = icon;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        if (this.toolPressed === icon) {
          this.toolPressed = '';
        }
      }
    })
    .onClick(() => onTap())
  }

  @Builder
  searchSuggestions() {
    Column({ space: 13 }) {
      Row({ space: 8 }) {
        AppIcon({ name: 'sparkle', iconSize: 19, color: AppTheme.primary })
        Text('大家都在搜').fontSize(14).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark)).layoutWeight(1)
        Text('点击即搜').fontSize(10).fontColor(AppTheme.muted(this.dark))
      }.width('100%')

      Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
        ForEach(this.suggestions, (item: string) => {
          Text(item)
            .fontSize(12).fontColor(AppTheme.secondary(this.dark))
            .padding({ left: 13, right: 13, top: 8, bottom: 8 })
            .backgroundColor(AppTheme.soft(this.dark)).borderRadius(16)
            .onClick(() => {
              AppStore.addRecentSearch(item);
              this.search(item);
            })
        }, (item: string) => item)
      }.width('100%')

      Row({ space: 8 }) {
        AppIcon({ name: 'info', iconSize: 17, color: AppTheme.sage })
        Text('多个关键词用空格隔开，例如「牛肉 土豆」，会同时匹配两种食材。')
          .fontSize(11).lineHeight(17).fontColor(AppTheme.muted(this.dark)).layoutWeight(1)
      }.width('100%').alignItems(VerticalAlign.Top)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(19)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: -10 }))
      .animation({ duration: 240, curve: Curve.EaseOut }))
  }

  @Builder
  homeContent() {
    Column({ space: 22 }) {
      PageHeader({
        title: '今天做点好的。',
        subtitle: `${RECIPES.length} 道家常菜谱，从备菜到上桌，一步步陪你完成。`,
        compact: true
      })

      if (this.recent.length > 0 && this.query.length === 0) {
        Scroll() {
          Row({ space: 8 }) {
            AppIcon({ name: 'clock', iconSize: 19, color: AppTheme.muted(this.dark) })
            ForEach(this.recent.slice(0, 4), (item: string) => {
              Text(item)
                .fontSize(11).fontColor(AppTheme.secondary(this.dark))
                .maxLines(1)
                .padding({ left: 11, right: 11, top: 6, bottom: 6 })
                .backgroundColor(AppTheme.surface(this.dark)).borderRadius(14)
                .onClick(() => this.search(item))
            }, (item: string) => item)
          }
        }
        .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
      }

      GridRow({
        columns: 12,
        gutter: { x: 14, y: 14 },
        breakpoints: { value: ['560vp', '760vp', '1000vp', '1440vp'], reference: BreakpointsReference.ComponentSize }
      }) {
        GridCol({ span: { xs: 12, sm: 7, md: 7, lg: 8 } }) {
          HeroRecipeCard({
            recipeId: this.recommendationId,
            cardHeight: this.heroStacked ? 264 : 296,
            eyebrow: `${this.periodLabel}灵感`,
            onOpen: (id: number) => this.openRecipe(id)
          })
            .opacity(this.heroVisible ? 1 : 0)
            .scale({ x: this.heroVisible ? 1 : 0.97, y: this.heroVisible ? 1 : 0.97 })
            .animation({ duration: 260, curve: Curve.EaseOut })
        }
        GridCol({ span: { xs: 12, sm: 5, md: 5, lg: 4 } }) {
          if (this.heroStacked) {
            Row({ space: 12 }) {
              this.quickTool('随机选一道', '今天不纠结', 'shuffle', false, () => this.randomRecipe())
              this.quickTool('厨房计时器', '掌握火候', 'timer', true, () => this.goKitchen())
            }.width('100%')
          } else {
            Column({ space: 14 }) {
              this.quickTool('随机选一道', '让灵感替你做决定', 'shuffle', false, () => this.randomRecipe())
              this.quickTool('厨房计时器', '等待与火候从容掌握', 'timer', true, () => this.goKitchen())
            }.width('100%')
          }
        }
      }
      .width('100%')
      .onBreakpointChange((breakpoint: string) => {
        this.heroStacked = breakpoint === 'xs';
      })

      Column({ space: 13 }) {
        SectionTitle({ title: '按口味逛逛', actionText: '全部', onAction: () => this.openCategory('all', '全部菜谱') })
        List({ space: 8 }) {
          ForEach(CATEGORIES, (category: CategoryInfo) => {
            ListItem() {
              Column({ space: 6 }) {
                CategoryMark({ category: category, markSize: 29, radius: 15 })
                  .width(62).height(62)
                Text(category.name).fontSize(12).fontColor(AppTheme.text(this.dark))
                Text(`${this.countCategory(category.key)} 道`).fontSize(9).fontColor(AppTheme.muted(this.dark))
              }
              .width(70)
              .onClick(() => this.openCategory(category.key, category.name))
            }
          }, (category: CategoryInfo) => category.key)
        }
        .listDirection(Axis.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .height(104)
      }.width('100%')

      Column({ space: 14 }) {
        SectionTitle({
          title: `${this.periodLabel}推荐`,
          subtitle: '每次打开都有新选择',
          actionText: '换一批',
          onAction: () => this.rollRecommendations(true)
        })
        GridRow({ columns: 12, gutter: { x: 12, y: 14 } }) {
          ForEach(this.pickIds, (id: number, index: number) => {
            GridCol({ span: { xs: 6, sm: 4, md: 4, lg: 3 } }) {
              RecipeCard({ recipeId: id, index: index, onOpen: (recipeId: number) => this.openRecipe(recipeId) })
            }
          }, (id: number) => `${id}-${this.recommendationId}`)
        }.width('100%')
      }.width('100%')

      Column({ space: 12 }) {
        SectionTitle({ title: '厨房基本功', actionText: '全部指南', onAction: () => this.goKitchen() })
        ForEach(ARTICLES.slice(0, 2), (article: TipArticle) => {
          Row({ space: 13 }) {
            if (article.cover) {
              Image($rawfile(`images/${article.cover}`))
                .width(86).height(72).objectFit(ImageFit.Cover).borderRadius(15)
            } else {
              Stack() {
                Text(article.mark).fontSize(28).fontFamily('Cook Serif').fontColor(AppTheme.sage)
              }.width(86).height(72).backgroundColor(AppTheme.soft(this.dark)).borderRadius(15)
            }
            Column({ space: 6 }) {
              Text(article.category).fontSize(10).fontColor(AppTheme.sage)
              Text(article.title).fontSize(16).fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.text(this.dark)).maxLines(1)
              Text(article.summary).fontSize(11).fontColor(AppTheme.secondary(this.dark))
                .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .layoutWeight(1).alignItems(HorizontalAlign.Start)
            AppIcon({ name: 'arrowRight', iconSize: 18, color: AppTheme.muted(this.dark) })
          }
          .width('100%').padding(10)
          .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)
          .onClick(() => AppNavigator.article(this.navStack, article.id))
        }, (article: TipArticle) => `${article.id}`)
      }.width('100%')

      Row({ space: 7 }) {
        AppIcon({ name: 'book', iconSize: 18, color: AppTheme.muted(this.dark) })
        Text(`HowToCook 开源社区 · ${RECIPES.length} 道菜谱 · 全部离线可用`)
          .fontSize(10).fontColor(AppTheme.muted(this.dark)).maxLines(1)
      }.width('100%').justifyContent(FlexAlign.Center).padding({ top: 2, bottom: 8 })
    }
    .width('100%')
    .padding({ top: 10, bottom: 24 })
    .opacity(this.reveal ? 1 : 0)
    .translate({ y: this.reveal ? 0 : 14 })
    .animation({ duration: 420, curve: Curve.EaseOut })
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Column({ space: 3 }) {
          Text('HOW TO COOK · 家常厨房')
            .fontSize(9).letterSpacing(1.8).fontColor(AppTheme.primary)
          Text(this.greeting()).fontSize(12).fontColor(AppTheme.secondary(this.dark))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Stack() {
          Circle({ width: 48, height: 48 }).fill(AppTheme.surface(this.dark))
          AppIcon({ name: this.dark ? 'moon' : 'sun', iconSize: 25, color: AppTheme.secondary(this.dark) })
        }
        .onClick(() => AppStore.setDark(!this.dark))
      }.width('100%')

      this.searchBar()

      if (this.query.trim().length > 0) {
        if (this.resultCount === 0) {
          Scroll() {
            EmptyState({
              icon: 'search', title: `没有找到「${this.query}」`,
              message: '试试减少关键词，或搜索更常见的食材名称。',
              actionText: '清空搜索', onAction: () => this.clearSearch(true)
            })
          }.layoutWeight(1).scrollBar(BarState.Off)
        } else {
          Row() {
            Text(`找到 ${this.resultCount} 道菜`).fontSize(13).fontColor(AppTheme.secondary(this.dark)).layoutWeight(1)
            Text('菜名与相关度排序').fontSize(10).fontColor(AppTheme.muted(this.dark))
          }.width('100%')
          GridRow({
            columns: 12,
            breakpoints: { value: ['600vp', '840vp', '1200vp'], reference: BreakpointsReference.ComponentSize }
          }) {
            GridCol({ span: 12 }) {
              Grid() {
                LazyForEach(this.source, (id: number, index: number) => {
                  GridItem() {
                    RecipeRow({ recipeId: id, onOpen: (recipeId: number) => this.openRecipe(recipeId) })
                      .opacity(this.resultReveal ? 1 : 0)
                      .translate({ y: this.resultReveal ? 0 : 10 })
                      .animation({ duration: 280, delay: Math.min(index % 6, 5) * 35, curve: Curve.EaseOut })
                  }
                }, (id: number) => `${id}-${this.query}`)
              }
              .columnsTemplate(this.resultColumns())
              .columnsGap(12).rowsGap(12)
              .width('100%').height('100%').scrollBar(BarState.Off)
            }.height('100%')
          }
          .layoutWeight(1)
          .onBreakpointChange((breakpoint: string) => {
            this.columns = breakpoint === 'lg' || breakpoint === 'xl' ? 3 : breakpoint === 'sm' || breakpoint === 'md' ? 2 : 1;
          })
        }
      } else if (this.searchActive) {
        Scroll() {
          Column({ space: 16 }) {
            this.searchSuggestions()
            if (this.recent.length > 0) {
              Column({ space: 11 }) {
                Text('最近搜索').fontSize(13).fontWeight(FontWeight.Medium)
                  .fontColor(AppTheme.text(this.dark)).width('100%')
                Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
                  ForEach(this.recent.slice(0, 8), (item: string) => {
                    Row({ space: 5 }) {
                      AppIcon({ name: 'clock', iconSize: 15, color: AppTheme.muted(this.dark) })
                      Text(item).fontSize(12).fontColor(AppTheme.secondary(this.dark)).maxLines(1)
                    }
                    .padding({ left: 11, right: 12, top: 8, bottom: 8 })
                    .backgroundColor(AppTheme.surface(this.dark)).borderRadius(16)
                    .onClick(() => this.search(item))
                  }, (item: string) => item)
                }.width('100%')
              }.width('100%').alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')
          .padding({ top: 4, bottom: 24 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      } else {
        Scroll() {
          this.homeContent()
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.Top)
      }
    }
    .width('100%').height('100%')
    .padding({ left: 18, right: 18, top: 10, bottom: 8 })
    .constraintSize({ maxWidth: 1180 })
    .backgroundColor(AppTheme.bg(this.dark))
    .onAppear(() => {
      animateTo({ duration: 420, curve: Curve.EaseOut }, () => { this.reveal = true; });
    })
  }
}
