import { Recipe } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppIcon, appIconBox } from './AppIcon';
import { CategoryMark } from './Common';

@Component
export struct FavoriteButton {
  @Prop recipeId: number = 0;
  @Prop light: boolean = false;
  @Prop iconSize: number = 21;
  @Prop showLabel: boolean = false;
  @StorageProp('favorites') favorites: number[] = [];
  @StorageProp('darkMode') dark: boolean = false;
  @State pop: boolean = false;

  build() {
    Column({ space: 8 }) {
      Stack() {
        Circle({ width: appIconBox(this.iconSize, 24), height: appIconBox(this.iconSize, 24) })
          .fill(this.light ? '#521B1D18' : (this.isFavorite() ? AppTheme.primarySoft(this.dark) : AppTheme.alpha(AppTheme.surface(this.dark), 0.94)))
        AppIcon({
          name: 'heart',
          iconSize: this.iconSize,
          color: this.isFavorite() ? AppTheme.primary : (this.light ? '#FFFFFF' : '#4B5047'),
          filled: this.isFavorite()
        })
        .scale({ x: this.pop ? 1.24 : 1, y: this.pop ? 1.24 : 1 })
        .animation({ duration: 220, curve: Curve.EaseOut })
      }
      if (this.showLabel) {
        Text(this.isFavorite() ? '已收藏' : '收藏')
          .fontSize(14)
          .fontColor(this.isFavorite() ? AppTheme.primary : AppTheme.secondary(this.dark))
          .maxLines(1)
      }
    }
    .padding(8)
    .onClick(() => {
      animateTo({ duration: 150, curve: Curve.EaseOut }, () => { this.pop = true; });
      AppStore.toggleFavorite(this.recipeId);
      setTimeout(() => {
        animateTo({ duration: 240, curve: Curve.Friction }, () => { this.pop = false; });
      }, 120);
    })
    .accessibilityText(this.isFavorite() ? '取消收藏' : '收藏菜谱')
  }

  private isFavorite(): boolean {
    return this.favorites.includes(this.recipeId);
  }
}

@Component
export struct RecipeCard {
  @Prop recipeId: number = 0;
  @Prop index: number = 0;
  @State pressed: boolean = false;
  @State entered: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Column({ space: 0 }) {
      Stack() {
        if (this.recipe().cover.length > 0 && !this.imageFailed) {
          Image($rawfile(`images/${this.recipe().cover}`))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .onError(() => { this.imageFailed = true; })
        } else {
          CategoryMark({ category: Format.category(this.recipe().category), markSize: 44, radius: 0 })
        }
      }
      .width('100%')
      .aspectRatio(1.48)
      .clip(true)
      .backgroundColor(AppTheme.soft(this.dark))

      Column({ space: 10 }) {
        Text(this.recipe().name)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Text(Format.category(this.recipe().category).name)
          .fontSize(12)
          .fontColor(Format.category(this.recipe().category).color)
        if (this.recipe().minutes > 0) {
          Column({ space: 6 }) {
            AppIcon({ name: 'clock', iconSize: 13, color: AppTheme.muted(this.dark) })
            Text(this.recipe().duration)
              .fontSize(12)
              .fontColor(AppTheme.secondary(this.dark))
              .maxLines(1)
          }
          .alignItems(HorizontalAlign.Center)
        }
        FavoriteButton({ recipeId: this.recipeId, iconSize: 18, showLabel: true })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 14, bottom: 14 })
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(17)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .clip(true)
    .scale({ x: this.pressed ? 0.975 : 1, y: this.pressed ? 0.975 : 1 })
    .opacity(this.entered ? 1 : 0)
    .translate({ y: this.entered ? 12 : 0 })
    .animation({ duration: 320, delay: Math.min(this.index % 6, 5) * 35, curve: Curve.EaseOut })
    .onAppear(() => { this.entered = true; })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 130 }, () => { this.pressed = true; });
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        animateTo({ duration: 170, curve: Curve.EaseOut }, () => { this.pressed = false; });
      }
    })
    .onClick(() => this.onOpen(this.recipeId))
    .accessibilityText(`${this.recipe().name}，${Format.category(this.recipe().category).name}`)
  }
}

@Component
export struct RecipeRow {
  @Prop recipeId: number = 0;
  @Prop showCategory: boolean = true;
  @State pressed: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Column({ space: 12 }) {
      Stack() {
        if (this.recipe().cover && !this.imageFailed) {
          Image($rawfile(`images/${this.recipe().cover}`))
            .width('100%').height('100%').objectFit(ImageFit.Cover)
            .onError(() => { this.imageFailed = true; })
        } else {
          CategoryMark({ category: Format.category(this.recipe().category), markSize: 32, radius: 14 })
        }
      }
      .width('100%')
      .aspectRatio(1.7)
      .borderRadius(14)
      .clip(true)
      .backgroundColor(AppTheme.soft(this.dark))

      Text(this.recipe().name)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppTheme.text(this.dark))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Row({ space: 12 }) {
        if (this.showCategory) {
          Text(Format.category(this.recipe().category).name)
            .fontSize(12)
            .fontColor(Format.category(this.recipe().category).color)
        }
        if (this.recipe().minutes > 0) {
          Text(this.recipe().duration).fontSize(12).fontColor(AppTheme.muted(this.dark)).maxLines(1)
        }
        Text(`难度 ${this.recipe().difficulty}/5`).fontSize(12).fontColor(AppTheme.muted(this.dark)).maxLines(1)
      }
      .width('100%')

      FavoriteButton({ recipeId: this.recipeId, iconSize: 19, showLabel: true })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(17)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .scale({ x: this.pressed ? 0.985 : 1, y: this.pressed ? 0.985 : 1 })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 110 }, () => { this.pressed = true; });
      } else {
        animateTo({ duration: 170 }, () => { this.pressed = false; });
      }
    })
    .onClick(() => this.onOpen(this.recipeId))
  }
}

@Component
export struct HeroRecipeCard {
  @Prop recipeId: number = 0;
  @Prop cardHeight: number = 258;
  @Prop eyebrow: string = '';
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Stack({ alignContent: Alignment.BottomStart }) {
      if (this.recipe().cover && !this.imageFailed) {
        Image($rawfile(`images/${this.recipe().coverFull || this.recipe().cover}`))
          .width('100%').height('100%').objectFit(ImageFit.Cover)
          .onError(() => { this.imageFailed = true; })
      } else {
        CategoryMark({ category: Format.category(this.recipe().category), markSize: 82, radius: 22 })
      }
      Column()
        .width('100%').height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#00000000', 0.28], ['#1417121F', 0.5], ['#E6141712', 1.0]]
        })

      Column({ space: 12 }) {
        Text(this.recipe().name)
          .fontSize(30)
          .lineHeight(38)
          .fontFamily('Cook Serif')
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Flex({ wrap: FlexWrap.Wrap, space: { main: 18, cross: 12 } }) {
          if (this.recipe().minutes > 0) {
            Column({ space: 6 }) {
              AppIcon({ name: 'clock', iconSize: 17, color: '#FFFFFF' })
              Text(this.recipe().duration).fontSize(13).fontColor('#FFFFFF').maxLines(1)
            }.alignItems(HorizontalAlign.Center)
          }
          Column({ space: 6 }) {
            AppIcon({ name: 'flame', iconSize: 15, color: '#FFFFFF' })
            Text(`${this.recipe().difficulty}/5`).fontSize(13).fontColor('#FFFFFF')
          }.alignItems(HorizontalAlign.Center)
          Column({ space: 6 }) {
            AppIcon({ name: 'arrowRight', iconSize: 19, color: '#FFFFFF' })
            Text('开始做').fontSize(13).fontColor('#FFFFFF')
          }.alignItems(HorizontalAlign.Center)
          FavoriteButton({ recipeId: this.recipeId, light: true, iconSize: 21, showLabel: true })
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(18)
    }
    .width('100%')
    .constraintSize({ minHeight: this.cardHeight })
    .borderRadius(22)
    .clip(true)
    .onClick(() => this.onOpen(this.recipeId))
  }
}
