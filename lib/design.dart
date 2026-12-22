import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Design tokens taken from the design canvas. See docs/design-tokens.md.
abstract final class AppColors {
  static const primary = Color(0xFF2B4CFF);
  static const primaryDark = Color(0xFF1F3BD6); // links, active workout accents
  static const primaryTint = Color(0xFFE3E8FF); // icon chips
  static const primaryBarTrack = Color(0xFF6B83FF); // track on a primary card
  static const primaryBarSoft = Color(0xFFD5DCFF); // past chart bars
  static const ink = Color(0xFF0F172A); // text, dark button
  static const inkMuted = Color(0xFF475569); // secondary text
  static const inkFaint = Color(0xFF64748B); // chevrons
  static const placeholder = Color(0xFF94A3B8); // placeholder, disabled
  static const page = Color(0xFFEEF0F4); // page background, bar track
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0); // bars, inputs, header rule
  static const divider = Color(0xFFF1F5F9); // rows inside a card
  static const segmentTrack = Color(0xFFE2E6EE);
  static const destructive = Color(0xFFDC2626);
  static const destructiveTint = Color(0xFFFEE2E2);
  static const success = Color(0xFF16A34A);
  static const successTint = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);
  static const warningTint = Color(0xFFFEF3C7);
  static const warningInk = Color(0xFF92400E);
  static const sky = Color(0xFF0EA5E9); // Carbs bar
  static const superset = Color(0xFF8B5CF6); // stripe of a Superset
  static const supersetTint = Color(0xFFEDE9FE);
  static const supersetInk = Color(0xFF6D28D9);
  static const scrim = Color(0x730F172A); // 45% ink
  static const white = Color(0xFFFFFFFF); // text and icons on a filled or dark area
  static const transparent = Color(0x00000000);
  static const successBright = Color(0xFF4ADE80); // check on a dark message
  static const successDeep = Color(0xFF15803D);
  static const successInk = Color(0xFF14532D);
  static const primaryDeep = Color(0xFF1E40AF);
  static const primaryInk = Color(0xFF1E3A8A); // text on primaryTint
  static const primarySoft = Color(0xFF93C5FD); // link on a dark message, progress track
  static const selectedTint = Color(0xFFDBEAFE);
  static const warmUp = Color(0xFFC2410C); // mark of a warm-up Set
  static const warningDeep = Color(0xFFB45309); // warning icons
  static const warningDarkInk = Color(0xFF78350F);
  static const warningFaint = Color(0xFFFFFBEB); // warning banner
  static const destructiveFaint = Color(0xFFFEF2F2); // error banner
  static const destructiveLine = Color(0xFFFECACA);
  static const destructiveInk = Color(0xFF7F1D1D);
  static const night = Color(0xFF0B1220); // camera screens
  static const nightPanel = Color(0x0AFFFFFF);
  static const panel = Color(0xFFF8FAFC); // quiet box inside a card
  static const handle = Color(0xFFCBD5E1); // sheet handle, inactive step and marks
  static const shadow = Color(0x1F0F172A);
}

abstract final class AppRadius {
  static const double input = 12;
  static const double button = 12;
  static const double buttonSmall = 10;
  static const double card = 18;
  static const double hero = 22; // hero card, dialog
  static const double stat = 16; // small stat card
  static const double chip = 9; // icon chip
}

/// Text styles. Inter is the theme font (assets/fonts).
abstract final class AppText {
  static const _w6 = FontWeight.w600;
  static const pageTitle = TextStyle(fontFamily: 'Inter', fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w700, letterSpacing: -0.56);
  static const homeTitle = TextStyle(fontFamily: 'Inter', fontSize: 30, height: 34 / 30, fontWeight: FontWeight.w800, letterSpacing: -0.9);
  static const barTitle = TextStyle(fontFamily: 'Inter', fontSize: 18, fontWeight: _w6);
  static const sectionTitle = TextStyle(fontFamily: 'Inter', fontSize: 17, fontWeight: FontWeight.w700);
  static const cardTitle = TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: _w6);
  static const body = TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w500);
  static const bodySmall = TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppColors.inkMuted);
  static const label = TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: _w6, color: AppColors.inkMuted);
  static const caption = TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppColors.inkMuted);
  static const button = TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: _w6);
  static const input = TextStyle(fontFamily: 'Inter', fontSize: 16, color: AppColors.ink);

  /// Big numbers in Barlow Condensed, as in the design.
  static const stat = TextStyle(
      fontFamily: 'Barlow Condensed', fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()], color: AppColors.ink);
}

ShadDecoration _box(Color fill, Color line, double radius) => ShadDecoration(
      color: fill,
      border: ShadBorder.all(color: line, width: 1, radius: BorderRadius.circular(radius)),
    );

/// A rounded card with side margins on phones too. ShadDialog's default there is a full-width square panel.
const _dialog = ShadDialogTheme(
  radius: BorderRadius.all(Radius.circular(AppRadius.hero)),
  removeBorderRadiusWhenTiny: false,
  constraints: BoxConstraints(maxWidth: 340),
  backgroundColor: AppColors.card,
  padding: EdgeInsets.all(20),
  gap: 14,
  titleTextAlign: TextAlign.start,
  descriptionTextAlign: TextAlign.start,
);

/// Status bar icons for a light page. The whole app has it; a dark page puts [lightStatusIcons] over it.
const darkStatusIcons = SystemUiOverlayStyle(
    statusBarColor: AppColors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light);

/// Status bar icons for a dark or blue page.
const lightStatusIcons = SystemUiOverlayStyle(
    statusBarColor: AppColors.transparent, statusBarIconBrightness: Brightness.light, statusBarBrightness: Brightness.dark);

/// Wraps the whole app: Inter for every Text, dark status bar icons, and a phone-width column in the middle
/// of wide screens. The column moves aside for a camera cut-out at the left or right, so no page has to.
Widget appBuilder(BuildContext context, Widget? child) {
  final screen = MediaQuery.sizeOf(context).width;
  final inset = MediaQuery.paddingOf(context);
  final width = max(0.0, min(600.0, screen - inset.horizontal));
  final double left = ((screen - width) / 2).clamp(inset.left, max(inset.left, screen - inset.right - width)).toDouble();
  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: darkStatusIcons,
    child: ColoredBox(
      color: AppColors.page,
      child: Padding(
        padding: EdgeInsets.only(left: left, right: max(0, screen - left - width)),
        child: MediaQuery.removePadding(
          context: context,
          removeLeft: true,
          removeRight: true,
          child: DefaultTextStyle.merge(style: const TextStyle(fontFamily: 'Inter'), child: child!),
        ),
      ),
    ),
  );
}

/// [weekStartDay] is the first day of the week in every calendar.
ShadThemeData appTheme({int weekStartDay = DateTime.monday}) {
  const r = AppRadius.button;
  final buttonRadius = BorderRadius.circular(r);
  final base = ShadDecoration(border: ShadBorder.all(radius: buttonRadius));
  ShadButtonTheme button(Color bg, Color fg, {Color? line}) => ShadButtonTheme(
        height: 52,
        backgroundColor: bg,
        foregroundColor: fg,
        textStyle: AppText.button,
        decoration: ShadDecoration(
          border: ShadBorder.all(color: line ?? const Color(0x00000000), width: line == null ? 0 : 1, radius: buttonRadius),
        ),
      );
  return ShadThemeData(
    brightness: Brightness.light,
    textTheme: ShadTextTheme(family: 'Inter'),
    radius: BorderRadius.circular(r),
    colorScheme: const ShadSlateColorScheme.light(
      background: AppColors.page,
      foreground: AppColors.ink,
      card: AppColors.card,
      cardForeground: AppColors.ink,
      popover: AppColors.card,
      popoverForeground: AppColors.ink,
      primary: AppColors.primary,
      primaryForeground: Color(0xFFFFFFFF),
      secondary: AppColors.ink,
      secondaryForeground: Color(0xFFFFFFFF),
      muted: AppColors.page,
      mutedForeground: AppColors.inkMuted,
      accent: AppColors.primaryTint,
      accentForeground: AppColors.ink,
      destructive: AppColors.destructive,
      destructiveForeground: Color(0xFFFFFFFF),
      border: AppColors.border,
      input: AppColors.border,
      ring: AppColors.primary,
    ),
    primaryButtonTheme: button(AppColors.primary, const Color(0xFFFFFFFF)),
    secondaryButtonTheme: button(AppColors.ink, const Color(0xFFFFFFFF)),
    destructiveButtonTheme: button(AppColors.destructive, const Color(0xFFFFFFFF)),
    outlineButtonTheme: button(AppColors.card, AppColors.ink, line: AppColors.border),
    ghostButtonTheme: ShadButtonTheme(height: 44, textStyle: AppText.cardTitle, decoration: base),
    cardTheme: const ShadCardTheme(
      backgroundColor: AppColors.card,
      radius: BorderRadius.all(Radius.circular(AppRadius.card)),
      border: ShadBorder.none,
      shadows: [],
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    inputTheme: ShadInputTheme(
      style: AppText.input,
      placeholderStyle: AppText.input.copyWith(color: AppColors.placeholder),
      // ShadInput puts its content at the top, so equal vertical padding centres the text.
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      constraints: const BoxConstraints(minHeight: 48),
      decoration: _box(AppColors.card, AppColors.border, AppRadius.input),
    ),
    selectTheme: ShadSelectTheme(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: _box(AppColors.card, AppColors.border, AppRadius.input),
    ),
    calendarTheme: ShadCalendarTheme(weekStartsOn: weekStartDay),
    primaryDialogTheme: _dialog,
    alertDialogTheme: _dialog,
  );
}
