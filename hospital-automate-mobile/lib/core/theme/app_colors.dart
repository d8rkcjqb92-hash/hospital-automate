import 'package:flutter/painting.dart';

/// HMS colour tokens, copied from the web app's `src/index.css` @theme block
/// and its deep-teal page design (AppBackground.css, GuestHome.css) so web
/// and mobile share one palette.
///
/// The web app draws two kinds of surface:
/// * white inputs and popovers, with `ink` text;
/// * teal surfaces (the page canvas, the header and every card) with white
///   text. [canvas]/`onCanvas*` and [card]/`onCard*`/`cardTint*` are that set.
abstract final class AppColors {
  // Brand: deep clinical teal. 600 is the primary action colour.
  static const brand50 = Color(0xFFEEF8F8);
  static const brand100 = Color(0xFFD6EEEF);
  static const brand200 = Color(0xFFAFDDE0);
  static const brand300 = Color(0xFF7EC4CA);
  static const brand400 = Color(0xFF46A5AE);
  static const brand500 = Color(0xFF258893);
  static const brand600 = Color(0xFF186D79);
  static const brand700 = Color(0xFF155964);
  static const brand800 = Color(0xFF154A53);
  static const brand900 = Color(0xFF143E46);
  static const brand950 = Color(0xFF0B272D);

  // Accent: muted indigo, used sparingly.
  static const accent50 = Color(0xFFF2F3FB);
  static const accent100 = Color(0xFFE4E6F7);
  static const accent500 = Color(0xFF6369BB);
  static const accent600 = Color(0xFF4E54A3);
  static const accent700 = Color(0xFF414586);

  // Neutrals: cool blue-green grey.
  static const ink50 = Color(0xFFF5F7F8);
  static const ink100 = Color(0xFFEDF0F2);
  static const ink200 = Color(0xFFE0E5E9);
  static const ink300 = Color(0xFFC8D0D6);
  static const ink400 = Color(0xFF8D99A4);
  static const ink500 = Color(0xFF56636F);
  static const ink600 = Color(0xFF4D5965);
  static const ink700 = Color(0xFF3B4652);
  static const ink800 = Color(0xFF27303A);
  static const ink900 = Color(0xFF172029);
  static const ink950 = Color(0xFF0D1319);

  // Status colours.
  static const green500 = Color(0xFF2F9A5C);
  static const green600 = Color(0xFF23804A);
  static const green700 = Color(0xFF1D683D);
  static const red500 = Color(0xFFD9493C);
  static const red600 = Color(0xFFBE3529);
  static const red700 = Color(0xFF9D2B21);
  static const amber500 = Color(0xFFD48F12);
  static const amber600 = Color(0xFFA86D0B);
  static const amber700 = Color(0xFF87560D);

  // Page canvas and its backdrop gradient (AppBackground.css): deep teal,
  // with white text on it (`.hms-page-dark.hms-surface-dark`).
  static const canvas = Color(0xFF005455);
  static const canvasTop = Color(0xFF004A4B);
  static const canvasBottom = Color(0xFF004D4F);

  /// Light dot grid over the canvas, as the web draws it
  /// (`.hms-backdrop__grid`): rgb(190 246 248 / 0.8).
  static const canvasDot = Color(0xCCBEF6F8);

  /// The three blurred colour washes behind the dots (`.hms-backdrop__wash--*`),
  /// each at the web's 0.35 layer opacity: rgb(0 120 124 / 0.6),
  /// rgb(0 110 116 / 0.55) and rgb(0 96 98 / 0.55).
  static const canvasWashBrand = Color(0x3600787C);
  static const canvasWashAccent = Color(0x31006E74);
  static const canvasWashMint = Color(0x31006062);

  /// Text written straight on the canvas.
  static const onCanvas = Color(0xFFFFFFFF);

  /// Secondary text on the canvas (`text-white/85`).
  static const onCanvasMuted = Color(0xD9FFFFFF);

  /// Chevrons and quiet icons on the canvas (white/60).
  static const onCanvasSubtle = Color(0x99FFFFFF);

  // Light surfaces: popovers, dialogs, inputs on the canvas.
  static const surface = Color(0xFFFFFFFF);
  static const line = ink200;
  static const lineStrong = ink300;

  // Teal surfaces: header and cards (`--card-surface`, `--card-raised`).
  static const card = Color(0xFF03656A);
  static const cardRaised = Color(0xFF02555A);

  /// Cyan card edge (`border-color: rgb(64 200 206 / 0.45)`).
  static const cardEdge = Color(0x7340C8CE);

  /// Glassy sheen over a card: white 6% fading out by 55%.
  static const cardSheen = Color(0x0FFFFFFF);

  /// Guest tiles (`.guest-glass`): a little lighter teal, stronger edge.
  static const glass = Color(0xFF03646A);
  static const glassEdge = Color(0x8040C8CE);

  /// Department icon well on a glass tile (`bg-[#08474d]/80`).
  static const glassIconWell = Color(0xCC08474D);

  /// Primary button fill on a teal surface (darker so it stays visible).
  static const cardButton = Color(0xFF0B4950);
  static const onCard = Color(0xFFFFFFFF);

  /// `--color-ink-300` inside a teal surface: quiet icons and chevrons.
  static const onCardMuted = Color(0xFF8CC3C9);

  /// `--color-line` inside a teal surface (white at 14%).
  static const onCardLine = Color(0x24FFFFFF);

  /// `--color-line-strong` inside a teal surface (white at 26%).
  static const onCardLineStrong = Color(0x42FFFFFF);

  /// `--color-ink-100` inside a teal surface: quiet fills and bar tracks.
  static const onCardFill = Color(0xFF125962);

  /// `--color-ink-50` inside a teal surface: hover / pressed rows.
  static const onCardHover = Color(0xFF135F69);

  // Tints inside a teal surface: color-mix(<tone> 30-32%, #0b3f46).
  static const cardTintBrand = Color(0xFF13565F);
  static const cardTintAccent = Color(0xFF274C6B);
  static const cardTintSuccess = Color(0xFF165A4D);
  static const cardTintWarning = Color(0xFF475736);
  static const cardTintDanger = Color(0xFF494243);

  // Sidebar: the same teal as the home page canvas, with light text, so the
  // drawer reads as part of the page instead of a near-black panel.
  static const sidebar = canvasTop;
  static const sidebarEdge = cardEdge;
  static const sidebarText = onCanvasMuted;
  static const sidebarIcon = onCardMuted;
  static const sidebarActiveText = brand800;
  static const sidebarActiveIcon = brand600;
  static const sidebarActiveFill = surface;
  static const sidebarTileFill = card;
  static const sidebarTileEdge = cardEdge;
  static const sidebarIconWell = glassIconWell;
  static const sidebarDivider = Color(0x1AFFFFFF); // white/10
  static const sidebarGroupLabel = onCardMuted;
  static const sidebarSubtitle = Color(0xB3AFDDE0); // brand-200/70
  static const sidebarFooterText = onCanvasMuted;
  static const brandMarkFill = Color(0x2646A5AE); // brand-400/15
  static const brandMarkRing = Color(0x4D7EC4CA); // brand-300/30

  /// Backdrop behind the mobile drawer (`bg-ink-950/50`).
  static const scrim = Color(0x800D1319);

  // Guest hero (GuestHome.css `.guest-hero`): teal gradient, dot grid,
  // cyan edge, white text.
  static const hero = Color(0xFF004446);
  static const heroStart = Color(0xFF003F41);
  static const heroMid = Color(0xFF004A4D);
  static const heroEnd = Color(0xFF005A5D);
  static const heroGlow = Color(0xE6005E62); // rgb(0 94 98 / 0.9)
  static const heroDot = Color(0x24FFFFFF); // white/14
  static const heroEdge = Color(0x6640C8CE); // rgb(64 200 206 / 0.4)
  static const heroEyebrow = Color(0xD9FFFFFF); // white/85
  static const heroBody = Color(0xE6FFFFFF); // white/90
  static const heroOutline = Color(0x59FFFFFF); // white/35
  static const heroOutlineFill = Color(0x0AFFFFFF); // white/4
  static const heroPrimaryText = Color(0xFF0A4F55);
}
