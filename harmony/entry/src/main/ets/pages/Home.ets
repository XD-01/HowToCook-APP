import { CATEGORIES, RECIPES, ARTICLES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, TipArticle } from '../models/Models';
import { Format } from '../utils/Format';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppStore } from '../utils/Store';
import { AppIcon } from '../components/AppIcon';
import { SectionTitle, PageHeader, CategoryMark, SearchEntry } from '../components/Common';
import { HeroRecipeCard, RecipeCard } from '../components/RecipeCards';

@Component
export struct HomePage {
  @Consume('navStack') navStack: NavPathStack;
  goSearch: () => void = () => {};
  goKitchen: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;
  @State rolling: boolean = false;
  @State reveal: boolean = false;
  @State pickSeed: number = 0;
  @State heroStacked: boolean = true;

  featuredIds(): number[] {
    const preferred = [22, 105, 45, 218, 257, 65, 103, 317];
    const available = preferred.filter((id: number) => Format.recipe(id).cover.length > 0);
    if (available.length >= 4) {
      return available;
    }
    return RECIPES.filter((item: Recipe) => item.featured && item.cover.length > 0).map((item: Recipe) => item.id);
  }

  dailyId(): number {
    const now = new Date();
    const day = Math.floor(now.getTime() / 86400000);
    const ids = this.featuredIds();
    return ids[day % ids.length];
  }

  quickPicks(): number[] {
    const seed = new Date().getDate() + this.pickSeed * 13;
    const withImages = RECIPES.filter((item: Recipe) => item.cover.length > 0);
    const result: number[] = [];
    let offset = 0;
    while (result.length < 6 && offset < withImages.length) {
      const index = (seed * 7 + offset * 47) % withImages.length;
      const id = withImages[index].id;
      if (!result.includes(id)) {
        result.push(id);
      }
      offset += 1;
    }
    return result;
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
    if (hour < 18) {
      return '下午好，准备今晚的灵感';
    }
    return '晚饭时间，给生活添点烟火';
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  openCategory(key: string, title: string): void {
    AppNavigator.category(this.navStack, key, title);
  }

  @Builder
  quickTool(title: string, subtitle: string, icon: string, sage: boolean, onTap: () => void) {
    Column({ space: 6 }) {
      Row() {
        Stack() {
          Circle({ width: 32, height: 32 })
            .fill(sage ? AppTheme.sageSoft(this.dark) : AppTheme.primarySoft(this.dark))
          AppIcon({ name: icon, iconSize: 17, color: sage ? AppTheme.sage : AppTheme.primary })
        }
        Blank()
        AppIcon({ name: 'arrowRight', iconSize: 14, color: AppTheme.muted(this.dark) })
      }.width('100%')
      Blank()
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.text(this.dark))
        .maxLines(1)
      Text(subtitle)
        .fontSize(10)
        .fontColor(AppTheme.secondary(this.dark))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .layoutWeight(this.heroStacked ? 1 : 0)
    .width('100%')
    .height(this.heroStacked ? 92 : 136)
    .padding(13)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(sage ? AppTheme.sageSoft(this.dark) : AppTheme.primarySoft(this.dark))
    .borderRadius(18)
    .onClick(() => onTap())
  }

  build() {
    Scroll() {
      Column({ space: 22 }) {
        Row() {
          Column({ space: 2 }) {
            Text('HOW TO COOK · 家常厨房')
              .fontSize(8).letterSpacing(1.8).fontColor(AppTheme.primary)
            Text(this.greeting())
              .fontSize(12).fontColor(AppTheme.secondary(this.dark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Stack() {
            Circle({ width: 36, height: 36 }).fill(AppTheme.surface(this.dark))
            AppIcon({ name: this.dark ? 'moon' : 'sun', iconSize: 17, color: AppTheme.secondary(this.dark) })
          }
          .onClick(() => AppStore.setDark(!this.dark))
        }
        .width('100%')

        PageHeader({
          title: '今天做点好的。',
          subtitle: `${RECIPES.length} 道家常菜谱，从备菜到上桌，一步步陪你完成。`,
          compact: true
        })

        SearchEntry({ onTap: () => this.goSearch() })

        GridRow({
          columns: 12,
          gutter: { x: 14, y: 14 },
          breakpoints: { value: ['560vp', '760vp', '1000vp', '1440vp'], reference: BreakpointsReference.ComponentSize }
        }) {
          GridCol({ span: { xs: 12, sm: 7, md: 7, lg: 8 } }) {
            HeroRecipeCard({
              recipeId: this.dailyId(),
              cardHeight: this.heroStacked ? 248 : 286,
              onOpen: (id: number) => this.openRecipe(id)
            })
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
          SectionTitle({
            title: '按口味逛逛',
            actionText: '全部',
            onAction: () => this.openCategory('all', '全部菜谱')
          })
          List({ space: 8 }) {
            ForEach(CATEGORIES, (category: CategoryInfo) => {
              ListItem() {
                Column({ space: 6 }) {
                  CategoryMark({ category: category, markSize: 25, radius: 14 })
                    .width(54).height(54)
                  Text(category.name).fontSize(11).fontColor(AppTheme.text(this.dark))
                  Text(`${this.countCategory(category.key)} 道`).fontSize(9).fontColor(AppTheme.muted(this.dark))
                }
                .width(62)
                .onClick(() => this.openCategory(category.key, category.name))
              }
            }, (category: CategoryInfo) => category.key)
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(94)
        }
        .width('100%')

        Column({ space: 14 }) {
          SectionTitle({
            title: '最近值得做',
            subtitle: '来自社区的真实步骤与图片',
            actionText: '换一批',
            onAction: () => this.refreshPicks()
          })
          if (this.reveal) {
            GridRow({ columns: 12, gutter: { x: 12, y: 14 } }) {
              ForEach(this.quickPicks(), (id: number, index: number) => {
                GridCol({ span: { xs: 6, sm: 4, md: 4, lg: 3 } }) {
                  RecipeCard({ recipeId: id, index: index, onOpen: (recipeId: number) => this.openRecipe(recipeId) })
                }
              }, (id: number) => `${id}-${this.pickSeed}`)
            }
            .width('100%')
          }
        }
        .width('100%')

        Column({ space: 12 }) {
          SectionTitle({ title: '厨房基本功', actionText: '全部指南', onAction: () => this.goKitchen() })
          ForEach(ARTICLES.slice(0, 2), (article: TipArticle) => {
            Row({ space: 12 }) {
              Stack() {
                if (article.cover) {
                  Image($rawfile(`images/${article.cover}`))
                    .width('100%').height('100%').objectFit(ImageFit.Cover)
                } else {
                  Text(article.mark).fontSize(24).fontFamily('Cook Serif').fontColor(AppTheme.sage)
                }
              }
              .width(62).height(62).backgroundColor(AppTheme.soft(this.dark)).borderRadius(14).clip(true)
              Column({ space: 5 }) {
                Text(article.category).fontSize(9).fontColor(AppTheme.sage)
                Text(article.title).fontSize(15).fontWeight(FontWeight.Medium)
                  .fontColor(AppTheme.text(this.dark)).maxLines(1)
                Text(article.summary).fontSize(10).fontColor(AppTheme.secondary(this.dark))
                  .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start)
              AppIcon({ name: 'arrowRight', iconSize: 15, color: AppTheme.muted(this.dark) })
            }
            .width('100%')
            .padding(9)
            .backgroundColor(AppTheme.surface(this.dark))
            .borderRadius(16)
            .onClick(() => AppNavigator.article(this.navStack, article.id))
          }, (article: TipArticle) => `${article.id}`)
        }
        .width('100%')

        Row({ space: 7 }) {
          AppIcon({ name: 'book', iconSize: 13, color: AppTheme.muted(this.dark) })
          Text(`HowToCook 开源社区 · ${RECIPES.length} 道菜谱 · 全部离线可用`)
            .fontSize(9).fontColor(AppTheme.muted(this.dark))
            .maxLines(1)
        }
        .width('100%').justifyContent(FlexAlign.Center).padding({ top: 2, bottom: 8 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 10, bottom: 24 })
      .constraintSize({ maxWidth: 1180 })
    }
    .width('100%').height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .backgroundColor(AppTheme.bg(this.dark))
    .onAppear(() => { this.reveal = true; })
  }

  refreshPicks(): void {
    this.pickSeed += 1;
    this.reveal = true;
  }

  countCategory(key: string): number {
    return RECIPES.filter((item: Recipe) => item.category === key).length;
  }

  randomRecipe(): void {
    animateTo({ duration: 150 }, () => { this.rolling = true; });
    const id = RECIPES[Math.floor(Math.random() * RECIPES.length)].id;
    setTimeout(() => {
      animateTo({ duration: 180 }, () => { this.rolling = false; });
      this.openRecipe(id);
    }, 160);
  }
}
