import { CATEGORIES, RECIPES, ARTICLES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, TipArticle } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { Format } from '../utils/Format';
import { AppNavigator } from '../utils/AppNavigator';
import { AppStore } from '../utils/Store';
import { RecipeDataSource } from '../utils/RecipeDataSource';
import { LengthMetrics } from '@kit.ArkUI';
import { AppIcon, appIconBox } from '../components/AppIcon';
import { PageHeader, CategoryMark } from '../components/Common';

@Component
export struct HomePage {
  @Consume('navStack') navStack: NavPathStack;
  goKitchen: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('recentSearches') recent: string[] = [];
  @StorageProp('favorites') favorites: number[] = [];
  @State reveal: boolean = false;
  @State heroVisible: boolean = true;
  @State recommendationId: number = 1;
  @State pickIds: number[] = [];
  @State periodLabel: string = '今日灵感';
  @State query: string = '';
  @State searchFocused: boolean = false;
  @State searchActive: boolean = false;
  @State resultCount: number = 0;
  @State columns: number = 1;
  @State resultReveal: boolean = false;
  @State imageFailedIds: number[] = [];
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

  homeRecipe(id: number): Recipe {
    return Format.recipe(id);
  }

  markImageFailed(id: number): void {
    if (this.imageFailedIds.indexOf(id) < 0) {
      this.imageFailedIds = this.imageFailedIds.concat(id);
    }
  }

  homeCover(id: number, hero: boolean): string {
    const recipe = this.homeRecipe(id);
    if (hero && recipe.coverFull.length > 0) {
      return recipe.coverFull;
    }
    return recipe.cover;
  }

  @Builder
  recipeCard(id: number, hero: boolean = false) {
    Column({ space: 12 }) {
      Column({ space: 12 }) {
        Stack() {
          if (this.homeRecipe(id).cover.length > 0 && this.imageFailedIds.indexOf(id) < 0) {
            Image($rawfile(`images/${this.homeCover(id, hero)}`))
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
              .onError(() => this.markImageFailed(id))
          } else {
            CategoryMark({ category: Format.category(this.homeRecipe(id).category), markSize: 38, radius: 0 })
          }
        }
        .width('100%')
        .aspectRatio(hero ? 1.35 : 1.7)
        .clip(true)
        .borderRadius(17)
        .backgroundColor(AppTheme.soft(this.dark))

        Text(this.homeRecipe(id).name)
          .fontSize(hero ? 24 : 18)
          .lineHeight(hero ? 31 : 24)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark))
          .maxLines(2)
          .width('100%')

        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(6) } }) {
          if (hero) {
            Text(`${this.periodLabel}灵感`).fontSize(12).fontColor(AppTheme.primary)
          }
          Text(Format.category(this.homeRecipe(id).category).name)
            .fontSize(12).fontColor(Format.category(this.homeRecipe(id).category).color)
          if (this.homeRecipe(id).minutes > 0) {
            Text(this.homeRecipe(id).duration).fontSize(12).fontColor(AppTheme.muted(this.dark))
          }
          Text(`难度 ${this.homeRecipe(id).difficulty}/5`).fontSize(12).fontColor(AppTheme.muted(this.dark))
        }.width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .onClick(() => this.openRecipe(id))

      Flex({
        wrap: FlexWrap.Wrap,
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center,
        space: { main: LengthMetrics.vp(14), cross: LengthMetrics.vp(10) }
      }) {
        Stack() {
          AppIcon({
            name: 'heart',
            iconSize: 19,
            color: this.favorites.includes(id) ? AppTheme.primary : AppTheme.secondary(this.dark),
            filled: this.favorites.includes(id)
          })
        }
        .width(appIconBox(19, 8))
        .height(appIconBox(19, 8))
        .borderRadius(32)
        .backgroundColor(AppTheme.soft(this.dark))
        .onClick(() => AppStore.toggleFavorite(id))
        .accessibilityText(this.favorites.includes(id) ? '取消收藏' : '收藏菜谱')

        if (hero) {
          Row({ space: 8 }) {
            Text('开始做').fontSize(14).fontColor(AppTheme.primary)
            AppIcon({ name: 'arrowRight', iconSize: 18, color: AppTheme.muted(this.dark) })
          }
          .alignItems(VerticalAlign.Center)
          .onClick(() => this.openRecipe(id))
        } else {
          AppIcon({ name: 'arrowRight', iconSize: 18, color: AppTheme.muted(this.dark) })
            .onClick(() => this.openRecipe(id))
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(20)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
  }

  @Builder
  searchBar() {
    Column({ space: 12 }) {
      Flex({
        wrap: FlexWrap.Wrap,
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center,
        space: { main: LengthMetrics.vp(12), cross: LengthMetrics.vp(12) }
      }) {
        AppIcon({ name: 'search', iconSize: 23, color: this.searchFocused ? AppTheme.primary : AppTheme.secondary(this.dark) })
        if (this.query.length > 0) {
          Stack() {
            AppIcon({ name: 'close', iconSize: 19, color: AppTheme.secondary(this.dark) })
          }
          .width(appIconBox(19, 16))
          .height(appIconBox(19, 16))
          .borderRadius(32)
          .backgroundColor(AppTheme.soft(this.dark))
          .onClick(() => this.clearSearch(false))
          .accessibilityText('清空搜索')
        } else if (this.searchActive) {
          Text('取消').fontSize(14).fontColor(AppTheme.secondary(this.dark))
            .padding({ left: 14, right: 14, top: 10, bottom: 10 })
            .onClick(() => this.clearSearch(true))
        } else {
          Text('搜索').fontSize(14).fontColor(AppTheme.primary)
            .padding({ left: 16, right: 16, top: 10, bottom: 10 })
            .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(18)
        }
      }
      .width('100%')

      TextInput({ text: this.query, placeholder: '' })
        .width('100%')
        .height(50)
        .backgroundColor(AppTheme.soft(this.dark))
        .fontSize(16)
        .fontColor(AppTheme.text(this.dark))
        .placeholderColor(AppTheme.muted(this.dark))
        .caretColor(AppTheme.primary)
        .enterKeyType(EnterKeyType.Search)
        .borderRadius(15)
        .padding({ left: 14, right: 14 })
        .onFocus(() => {
          animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
            this.searchFocused = true;
            this.searchActive = true;
          });
        })
        .onBlur(() => { this.searchFocused = false; })
        .onChange((value: string) => this.search(value))
        .onSubmit(() => AppStore.addRecentSearch(this.query))
    }
    .width('100%')
    .padding(14)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(22)
    .border({ width: this.searchFocused ? 1.3 : 0.7, color: this.searchFocused ? AppTheme.primary : AppTheme.line(this.dark) })
    .shadow({ radius: this.searchFocused ? 16 : 0, color: AppTheme.alpha(AppTheme.primary, 0.10), offsetY: 5 })
    .animation({ duration: 220, curve: Curve.EaseOut })
  }

  @Builder
  sectionTitle(title: string, actionText: string, onAction: () => void) {
    Column({ space: 10 }) {
      Text(title)
        .fontSize(20)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
        .maxLines(2)
        .width('100%')
      if (actionText.length > 0) {
        Row({ space: 8 }) {
          Text(actionText).fontSize(13).fontColor(AppTheme.secondary(this.dark)).maxLines(1)
          AppIcon({ name: 'arrowRight', iconSize: 17, color: AppTheme.secondary(this.dark) })
        }
        .padding({ left: 14, right: 10, top: 6, bottom: 6 })
        .borderRadius(20)
        .backgroundColor(AppTheme.soft(this.dark))
        .alignItems(VerticalAlign.Center)
        .onClick(() => onAction())
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  quickTool(title: string, icon: string, sage: boolean, onTap: () => void) {
    Column({ space: 12 }) {
      AppIcon({ name: icon, iconSize: 27, color: sage ? AppTheme.sage : AppTheme.primary })
      Text(title).fontSize(16).fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.text(this.dark)).maxLines(2).textAlign(TextAlign.Center)
      AppIcon({ name: 'arrowRight', iconSize: 21, color: AppTheme.muted(this.dark) })
    }
    .width('100%')
    .padding(16)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(sage ? AppTheme.sageSoft(this.dark) : AppTheme.primarySoft(this.dark))
    .borderRadius(24)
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
    Column({ space: 15 }) {
      Flex({
        wrap: FlexWrap.Wrap,
        alignItems: ItemAlign.Center,
        space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(8) }
      }) {
        AppIcon({ name: 'sparkle', iconSize: 19, color: AppTheme.primary })
        Text('大家都在搜').fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark))
      }.width('100%')

      Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(10) } }) {
        ForEach(this.suggestions, (item: string) => {
          Text(item)
            .fontSize(14).fontColor(AppTheme.secondary(this.dark))
            .padding({ left: 16, right: 16, top: 11, bottom: 11 })
            .backgroundColor(AppTheme.soft(this.dark)).borderRadius(18)
            .onClick(() => {
              AppStore.addRecentSearch(item);
              this.search(item);
            })
        }, (item: string) => item)
      }.width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(22)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: -10 }))
      .animation({ duration: 240, curve: Curve.EaseOut }))
  }

  @Builder
  homeContent() {
    Column({ space: 22 }) {
      PageHeader({
        title: '今天做点好的。',
        compact: true
      })

      if (this.recent.length > 0 && this.query.length === 0) {
        Column({ space: 12 }) {
          AppIcon({ name: 'clock', iconSize: 19, color: AppTheme.muted(this.dark) })
          Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
            ForEach(this.recent.slice(0, 4), (item: string) => {
              Text(item)
                .fontSize(13).fontColor(AppTheme.secondary(this.dark))
                .maxLines(1)
                .padding({ left: 13, right: 13, top: 9, bottom: 9 })
                .backgroundColor(AppTheme.surface(this.dark)).borderRadius(16)
                .onClick(() => this.search(item))
            }, (item: string) => item)
          }.width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }

      GridRow({
        columns: 12,
        gutter: { x: 14, y: 14 },
        breakpoints: { value: ['560vp', '760vp', '1000vp', '1440vp'], reference: BreakpointsReference.ComponentSize }
      }) {
        GridCol({ span: { xs: 12, sm: 12, md: 12, lg: 8 } }) {
          Column() {
            this.recipeCard(this.recommendationId, true)
          }
          .width('100%')
          .opacity(this.heroVisible ? 1 : 0)
          .scale({ x: this.heroVisible ? 1 : 0.97, y: this.heroVisible ? 1 : 0.97 })
          .animation({ duration: 260, curve: Curve.EaseOut })
        }
        GridCol({ span: { xs: 12, sm: 12, md: 12, lg: 4 } }) {
          Column({ space: 14 }) {
            this.quickTool('随机选一道', 'shuffle', false, () => this.randomRecipe())
            this.quickTool('厨房计时器', 'timer', true, () => this.goKitchen())
          }.width('100%')
        }
      }
      .width('100%')

      Column({ space: 13 }) {
        this.sectionTitle('按口味逛逛', '全部', () => this.openCategory('all', '全部菜谱'))
        List({ space: 8 }) {
          ForEach(CATEGORIES, (category: CategoryInfo) => {
            ListItem() {
              Column({ space: 14 }) {
                CategoryMark({ category: category, markSize: 232, radius: 40 })
                  .width(496).height(496)
                Text(category.name).fontSize(24).fontColor(AppTheme.text(this.dark))
                Text(`${this.countCategory(category.key)} 道`).fontSize(18).fontColor(AppTheme.muted(this.dark))
              }
              .width(520)
              .padding({ bottom: 12 })
              .alignItems(HorizontalAlign.Center)
              .onClick(() => this.openCategory(category.key, category.name))
            }
          }, (category: CategoryInfo) => category.key)
        }
        .listDirection(Axis.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .height(540)
      }.width('100%')

      Column({ space: 14 }) {
        this.sectionTitle(`${this.periodLabel}推荐`, '换一批', () => this.rollRecommendations(true))
        GridRow({ columns: 12, gutter: { x: 12, y: 14 } }) {
          ForEach(this.pickIds, (id: number) => {
            GridCol({ span: { xs: 12, sm: 6, md: 4, lg: 3 } }) {
              this.recipeCard(id)
            }
          }, (id: number) => `${id}-${this.recommendationId}`)
        }.width('100%')
      }.width('100%')

      Column({ space: 14 }) {
        this.sectionTitle('厨房基本功', '全部指南', () => this.goKitchen())
        GridRow({ columns: 12, gutter: { x: 12, y: 12 } }) {
          ForEach(ARTICLES.slice(0, 2), (article: TipArticle) => {
            GridCol({ span: { xs: 12, sm: 6 } }) {
              Column({ space: 12 }) {
                Stack() {
                  if (article.cover) {
                    Image($rawfile(`images/${article.cover}`))
                      .width('100%').height('100%').objectFit(ImageFit.Cover)
                  } else {
                    Text(article.mark).fontSize(38).fontFamily('Cook Serif').fontColor(AppTheme.sage)
                  }
                }
                .width('100%')
                .aspectRatio(2.2)
                .clip(true)
                .backgroundColor(AppTheme.soft(this.dark))
                .borderRadius(17)

                Text(article.category).fontSize(12).fontColor(AppTheme.sage)
                Text(article.title).fontSize(18).fontWeight(FontWeight.Medium)
                  .fontColor(AppTheme.text(this.dark)).maxLines(2).width('100%')
                Row() {
                  Blank()
                  AppIcon({ name: 'arrowRight', iconSize: 18, color: AppTheme.muted(this.dark) })
                }.width('100%')
              }
              .width('100%')
              .padding(12)
              .alignItems(HorizontalAlign.Start)
              .backgroundColor(AppTheme.surface(this.dark))
              .borderRadius(20)
              .onClick(() => AppNavigator.article(this.navStack, article.id))
            }
          }, (article: TipArticle) => `${article.id}`)
        }.width('100%')
      }.width('100%')
    }
    .width('100%')
    .padding({ top: 10, bottom: 24 })
    .opacity(this.reveal ? 1 : 0)
    .translate({ y: this.reveal ? 0 : 14 })
    .animation({ duration: 420, curve: Curve.EaseOut })
  }

  @Builder
  emptyResults() {
    Column({ space: 18 }) {
      Text(`没有找到「${this.query}」`)
        .fontSize(20)
        .lineHeight(28)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .fontColor(AppTheme.text(this.dark))
        .maxLines(3)
        .width('100%')
      Text('清空搜索')
        .fontSize(15)
        .fontColor(Color.White)
        .padding({ left: 24, right: 24, top: 12, bottom: 12 })
        .backgroundColor(AppTheme.primary)
        .borderRadius(24)
        .onClick(() => this.clearSearch(true))
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 48, bottom: 48 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Blank()
        Stack() {
          AppIcon({ name: this.dark ? 'moon' : 'sun', iconSize: 25, color: AppTheme.secondary(this.dark) })
        }
        .width(appIconBox(25, 8))
        .height(appIconBox(25, 8))
        .borderRadius(36)
        .backgroundColor(AppTheme.surface(this.dark))
        .onClick(() => AppStore.setDark(!this.dark))
        .accessibilityText('切换深浅色模式')
      }.width('100%')

      this.searchBar()

      if (this.query.trim().length > 0) {
        if (this.resultCount === 0) {
          Scroll() {
            this.emptyResults()
          }.layoutWeight(1).scrollBar(BarState.Off)
        } else {
          Text(`找到 ${this.resultCount} 道菜`)
            .fontSize(14)
            .fontColor(AppTheme.secondary(this.dark))
            .width('100%')
          GridRow({
            columns: 12,
            breakpoints: { value: ['600vp', '840vp', '1200vp'], reference: BreakpointsReference.ComponentSize }
          }) {
            GridCol({ span: 12 }) {
              Grid() {
                LazyForEach(this.source, (id: number, index: number) => {
                  GridItem() {
                    Column() {
                      this.recipeCard(id)
                    }
                    .width('100%')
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
                    Text(item)
                      .fontSize(14).fontColor(AppTheme.secondary(this.dark)).maxLines(1)
                      .padding({ left: 14, right: 14, top: 10, bottom: 10 })
                      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)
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
    .padding({ left: 10, right: 10, top: 10, bottom: 8 })
    .constraintSize({ maxWidth: 1180 })
    .backgroundColor(AppTheme.bg(this.dark))
    .onAppear(() => {
      animateTo({ duration: 420, curve: Curve.EaseOut }, () => { this.reveal = true; });
    })
  }
}
