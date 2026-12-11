import { CATEGORIES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, RouteParam } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon, appIconBox } from '../components/AppIcon';
import { CategoryMark } from '../components/Common';
import { LengthMetrics } from '@kit.ArkUI';

export interface CategoryParam extends RouteParam {
  key: string;
  title: string;
}

@Component
export struct CategoryPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: CategoryParam = { id: 0, key: 'all', title: '全部菜谱' };
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('favorites') favorites: number[] = [];
  @State activeCategory: string = 'all';
  @State sortMode: number = 0;
  @State enter: boolean = false;
  @State imageFailedIds: number[] = [];
  @State ids: number[] = [];

  aboutToAppear(): void {
    this.activeCategory = this.param.key;
    this.updateData();
  }

  updateData(): void {
    let ids = Format.recipeIdsByCategory(this.activeCategory);
    if (this.sortMode === 1) {
      ids = ids.sort((a: number, b: number) => Format.recipe(a).minutes - Format.recipe(b).minutes);
    } else if (this.sortMode === 2) {
      ids = ids.sort((a: number, b: number) => Format.recipe(a).difficulty - Format.recipe(b).difficulty);
    } else if (this.sortMode === 3) {
      ids = ids.sort((a: number, b: number) => Format.recipe(b).id - Format.recipe(a).id);
    }
    this.ids = ids;
  }

  recipe(id: number): Recipe {
    return Format.recipe(id);
  }

  isFavorite(id: number): boolean {
    return this.favorites.includes(id);
  }

  markImageFailed(id: number): void {
    if (!this.imageFailedIds.includes(id)) {
      this.imageFailedIds = [...this.imageFailedIds, id];
    }
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  @Builder
  sortChip(label: string, mode: number) {
    Text(label)
      .fontSize(12)
      .lineHeight(20)
      .fontColor(this.sortMode === mode ? Color.White : AppTheme.secondary(this.dark))
      .padding({ left: 14, right: 14, top: 10, bottom: 10 })
      .backgroundColor(this.sortMode === mode ? AppTheme.primary : AppTheme.surface(this.dark))
      .borderRadius(20)
      .border({ width: 0.6, color: this.sortMode === mode ? AppTheme.primary : AppTheme.line(this.dark) })
      .onClick(() => {
        this.sortMode = mode;
        this.updateData();
      })
  }

  @Builder
  favoriteAction(id: number) {
    Column({ space: 8 }) {
      AppIcon({
        name: 'heart',
        iconSize: 18,
        color: this.isFavorite(id) ? AppTheme.primary : AppTheme.secondary(this.dark),
        filled: this.isFavorite(id)
      })
      Text(this.isFavorite(id) ? '已收藏' : '收藏')
        .fontSize(13).lineHeight(20)
        .fontColor(this.isFavorite(id) ? AppTheme.primary : AppTheme.secondary(this.dark))
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor(AppTheme.soft(this.dark))
    .borderRadius(24)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => AppStore.toggleFavorite(id))
    .accessibilityText(this.isFavorite(id) ? '取消收藏' : '收藏菜谱')
  }

  @Builder
  recipeCard(id: number) {
    Column({ space: 12 }) {
      Stack() {
        if (this.recipe(id).cover.length > 0 && !this.imageFailedIds.includes(id)) {
          Image($rawfile(`images/${this.recipe(id).cover}`))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .onError(() => this.markImageFailed(id))
        } else {
          CategoryMark({ category: Format.category(this.recipe(id).category), markSize: 44, radius: 0 })
        }
      }
      .width('100%')
      .aspectRatio(1.48)
      .clip(true)
      .borderRadius({ topLeft: 17, topRight: 17 })
      .backgroundColor(AppTheme.soft(this.dark))
      .onClick(() => this.openRecipe(id))

      Column({ space: 10 }) {
        Text(this.recipe(id).name)
          .fontSize(17).lineHeight(25).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark))
          .width('100%')
          .onClick(() => this.openRecipe(id))

        Flex({
          wrap: FlexWrap.Wrap,
          space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(6) }
        }) {
          Text(Format.category(this.recipe(id).category).name)
            .fontSize(12).lineHeight(20)
            .fontColor(Format.category(this.recipe(id).category).color)
          if (this.recipe(id).minutes > 0) {
            Text(this.recipe(id).duration)
              .fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
          }
          Text(`难度 ${this.recipe(id).difficulty}/5`)
            .fontSize(12).lineHeight(20).fontColor(AppTheme.muted(this.dark))
        }
        .width('100%')
        .onClick(() => this.openRecipe(id))

        Column({ space: 10 }) {
          Text('查看菜谱')
            .fontSize(14).lineHeight(22).fontColor(AppTheme.primary)
            .width('100%')
            .onClick(() => this.openRecipe(id))
          this.favoriteAction(id)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 14, right: 14, top: 2, bottom: 14 })
    }
    .width('100%')
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(17)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .clip(true)
  }

  build() {
    Scroll() {
      Column({ space: 13 }) {
      Column({ space: 10 }) {
        Row() {
          Stack() {
            Circle({ width: appIconBox(25), height: appIconBox(25) }).fill(AppTheme.surface(this.dark))
            AppIcon({ name: 'arrowLeft', iconSize: 25, color: AppTheme.text(this.dark) })
          }
          .width(appIconBox(25))
          .height(appIconBox(25))
          .onClick(() => this.navStack.pop())
          .accessibilityText('返回')
          Blank()
        }.width('100%')

        Row({ space: 12 }) {
          Text(this.activeCategory === 'all' ? '全部菜谱' : Format.category(this.activeCategory).name)
            .fontSize(24).lineHeight(32).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.text(this.dark)).layoutWeight(1)
          Text(`${this.ids.length} 道菜`)
            .fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
        }.width('100%').alignItems(VerticalAlign.Center)
      }.width('100%').alignItems(HorizontalAlign.Start)

      List({ space: 10 }) {
        ListItem() {
          Row({ space: 8 }) {
            Text('全部')
              .fontSize(12)
              .lineHeight(20)
              .fontColor(this.activeCategory === 'all' ? Color.White : AppTheme.secondary(this.dark))
              .padding({ left: 15, right: 15, top: 10, bottom: 10 })
              .backgroundColor(this.activeCategory === 'all' ? AppTheme.text(this.dark) : AppTheme.surface(this.dark))
              .borderRadius(20)
              .onClick(() => {
                this.activeCategory = 'all';
                this.updateData();
              })
            ForEach(CATEGORIES, (category: CategoryInfo) => {
              Row({ space: 8 }) {
                Circle({ width: 6, height: 6 }).fill(category.color)
                Text(category.name)
                  .fontSize(12).lineHeight(20)
                  .fontColor(this.activeCategory === category.key ? '#FFFFFF' : AppTheme.secondary(this.dark))
              }
              .alignItems(VerticalAlign.Center)
              .padding({ left: 13, right: 13, top: 10, bottom: 10 })
              .backgroundColor(this.activeCategory === category.key ? AppTheme.primary : AppTheme.surface(this.dark))
              .borderRadius(20)
              .onClick(() => {
                this.activeCategory = category.key;
                this.updateData();
              })
            }, (category: CategoryInfo) => category.key)
          }.padding({ right: 16 })
        }
      }
      .listDirection(Axis.Horizontal).scrollBar(BarState.Off).width('100%').height(46)

      Scroll() {
        Row({ space: 8 }) {
          this.sortChip('推荐', 0)
          this.sortChip('最快上桌', 1)
          this.sortChip('简单优先', 2)
        }
        .padding({ right: 12 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

      if (this.ids.length === 0) {
        Text('这个分类还没有菜谱')
          .fontSize(18).lineHeight(28).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.text(this.dark)).textAlign(TextAlign.Center).width('100%')
          .padding({ left: 24, right: 24, top: 54, bottom: 54 })
      } else {
        GridRow({
          columns: 12,
          gutter: { x: 14, y: 16 },
          breakpoints: { value: ['600vp', '840vp', '1000vp', '1440vp'], reference: BreakpointsReference.ComponentSize }
        }) {
          ForEach(this.ids, (id: number) => {
            GridCol({ span: { xs: 12, sm: 6, md: 4, lg: 3 } }) {
              this.recipeCard(id)
            }
          }, (id: number) => `${id}-${this.sortMode}`)
        }
        .width('100%')
      }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%').height('100%')
    .scrollBar(BarState.Off)
    .align(Alignment.Top)
    .padding({ left: 12, right: 12, top: 12, bottom: 10 })
    .constraintSize({ maxWidth: 1180 })
    .backgroundColor(AppTheme.bg(this.dark))
    .opacity(this.enter ? 1 : 0)
    .translate({ y: this.enter ? 0 : 12 })
    .onAppear(() => {
      animateTo({ duration: 360, curve: Curve.EaseOut }, () => { this.enter = true; });
    })
  }
}
