export class AppTheme {
  static readonly primary: string = '#C64F2D';
  static readonly primaryDark: string = '#E47A55';
  static readonly sage: string = '#4F7468';
  static readonly gold: string = '#B98535';

  static bg(dark: boolean): string {
    return dark ? '#121512' : '#F7F4ED';
  }

  static surface(dark: boolean): string {
    return dark ? '#1C211C' : '#FFFCF6';
  }

  static surfaceRaised(dark: boolean): string {
    return dark ? '#252B24' : '#FFFFFF';
  }

  static text(dark: boolean): string {
    return dark ? '#F3F0E7' : '#252821';
  }

  static secondary(dark: boolean): string {
    return dark ? '#B4BCAF' : '#687065';
  }

  static muted(dark: boolean): string {
    return dark ? '#858E81' : '#92988D';
  }

  static line(dark: boolean): string {
    return dark ? '#31392F' : '#E7E0D4';
  }

  static soft(dark: boolean): string {
    return dark ? '#282F27' : '#EFE9DE';
  }

  static primarySoft(dark: boolean): string {
    return dark ? '#38261F' : '#F6E3D9';
  }

  static sageSoft(dark: boolean): string {
    return dark ? '#22322C' : '#E6EDE7';
  }

  static alpha(hex: string, opacity: number): string {
    const clean = hex.replace('#', '');
    const alpha = Math.round(Math.max(0, Math.min(1, opacity)) * 255)
      .toString(16).padStart(2, '0').toUpperCase();
    return `#${alpha}${clean.substring(0, 6).toUpperCase()}`;
  }

  static cardGradient(dark: boolean): [string, string] {
    return dark ? ['#232923', '#191E19'] : ['#FFFCF6', '#F1E9DC'];
  }
}
