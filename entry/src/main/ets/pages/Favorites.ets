import { Recipe } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { CategoryMark, PageHeader } from '../components/Common';
import { AppIcon } from '../components/AppIcon';
import { LengthMetrics } from '@kit.ArkUI';

@Component
export struct FavoritesPage {
  @Consume('navStack') navStack: NavPathStack;
  goSearch: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('favorites') @Watch('refresh') favorites: number[] = [];
  @StorageProp('cookedRecipes') @Watch('refresh') cooked: number[] = [];
  @State tab: number = 0;
  @State imageFailedIds: number[] = [];
  @State ids: number[] = [];

  aboutToAppear(): void {
    this.refresh();
  }

  refresh(): void {
    const ids = this.tab === 0 ? this.favorites : this.cooked;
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
  favoriteAction(id: number) {
    Column({ space: 8 }) {
      AppIcon({
        name: 'heart',
        iconSize: 18,
        color: this.isFavorite(id) ? AppTheme.primary : AppTheme.secondary(this.dark),
        filled: this.isFavorite(id)
      })
      Text(this.isFavorite(id) ? '取消收藏' : '收藏')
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
        if (this.recipe(id).cover && !this.imageFailedIds.includes(id)) {
          Image($rawfile(`images/${this.recipe(id).cover}`))
            .width('100%').height('100%').objectFit(ImageFit.Cover)
            .onError(() => this.markImageFailed(id))
        } else {
          CategoryMark({ category: Format.category(this.recipe(id).category), markSize: 38, radius: 14 })
        }
      }
      .width('100%')
      .aspectRatio(1.8)
      .borderRadius(14)
      .clip(true)
      .backgroundColor(AppTheme.soft(this.dark))
      .onClick(() => this.openRecipe(id))

      Text(this.recipe(id).name)
        .fontSize(18).lineHeight(26).fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.text(this.dark)).width('100%')
        .onClick(() => this.openRecipe(id))

      Flex({
        wrap: FlexWrap.Wrap,
        space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(6) }
      }) {
        Text(Format.category(this.recipe(id).category).name)
          .fontSize(12).lineHeight(20).fontColor(Format.category(this.recipe(id).category).color)
        if (this.recipe(id).minutes > 0) {
          Text(this.recipe(id).duration)
            .fontSize(12).lineHeight(20).fontColor(AppTheme.muted(this.dark))
        }
        Text(`难度 ${this.recipe(id).difficulty}/5`)
          .fontSize(12).lineHeight(20).fontColor(AppTheme.muted(this.dark))
      }
      .width('100%')

      Column({ space: 10 }) {
        Text('查看菜谱')
          .fontSize(14).lineHeight(22).fontColor(AppTheme.primary)
          .width('100%')
          .onClick(() => this.openRecipe(id))
        this.favoriteAction(id)
      }
      .width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(17)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
      PageHeader({ title: '我的小食集', compact: true })

      Row({ space: 10 }) {
        Column({ space: 6 }) {
          Text(String(this.favorites.length)).fontSize(25).lineHeight(32).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.primary)
          Text('收藏菜谱').fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Column({ space: 6 }) {
          Text(String(this.cooked.length)).fontSize(25).lineHeight(32).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.sage)
          Text('已经做过').fontSize(12).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      }
      .width('100%').padding(18)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(20)

      Row({ space: 20 }) {
        this.tabItem('想做', 0)
        this.tabItem('做过', 1)
        Blank()
        if (this.ids.length > 0) {
          Text(`${this.ids.length} 道`).fontSize(12).lineHeight(20).fontColor(AppTheme.muted(this.dark))
        }
      }.width('100%')

      if (this.ids.length === 0) {
        Column({ space: 24 }) {
          Text(this.tab === 0 ? '还没有收藏的菜谱' : '还没有完成过菜谱')
            .fontSize(20).lineHeight(30).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.text(this.dark)).textAlign(TextAlign.Center).width('100%')
          Button(this.tab === 0 ? '去发现菜谱' : '找一道菜来做')
            .constraintSize({ minHeight: 48 })
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .backgroundColor(AppTheme.primary).fontColor(Color.White).fontSize(15)
            .onClick(() => this.goSearch())
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 24, right: 24, top: 54, bottom: 54 })
      } else {
        GridRow({
          columns: 12,
          gutter: { x: 12, y: 12 },
          breakpoints: { value: ['600vp', '840vp', '1200vp'], reference: BreakpointsReference.ComponentSize }
        }) {
          ForEach(this.ids, (id: number) => {
            GridCol({ span: { xs: 12, md: 6, lg: 4 } }) {
              this.recipeCard(id)
            }
          }, (id: number) => `${id}-${this.tab}`)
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
    .padding({ left: 18, right: 18, top: 12, bottom: 10 })
    .constraintSize({ maxWidth: 1180 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 7 }) {
      Text(title)
        .fontSize(15).lineHeight(22)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
      Divider().width(24).strokeWidth(3).color(this.tab === index ? AppTheme.primary : Color.Transparent)
        .borderRadius(2)
    }.onClick(() => {
      animateTo({ duration: 220, curve: Curve.EaseOut }, () => { this.tab = index; });
      this.refresh();
    })
  }
}
