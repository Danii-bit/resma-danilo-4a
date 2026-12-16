import 'package:flutter/material.dart';

/// The Q-Tales design tokens.
///
/// One source of truth for colour, type, spacing, shape, elevation and motion.
/// Screens must read from here instead of writing their own literals; that is
/// the whole point of the file.
///
/// ## Colour direction
///
/// The interface is a blue storybook: deep blue for primary actions, sky blue
/// for atmosphere, soft white and pale blue for paper surfaces, navy for text,
/// and a restrained gold for paths, stars and rewards.
///
/// Natural greens remain in [forest], [leaf], [meadow] and the landscape
/// painters. They describe the world, not the interface, and must not be used
/// for buttons, cards or navigation.
abstract final class QTalesColors {
  // --- Primary: deep storybook blue ---------------------------------------
  static const primary = Color(0xFF15508A);
  static const primaryDeep = Color(0xFF0E3A66);
  static const primaryLight = Color(0xFF2F74B3);
  static const primarySoft = Color(0xFFD8EBFA);
  static const primaryInk = Color(0xFF0B2D4F);

  // --- Secondary: sky blue ------------------------------------------------
  static const secondary = Color(0xFF236E9E);
  static const secondaryDeep = Color(0xFF185577);
  static const secondarySoft = Color(0xFFD6EEFB);

  // --- Sky and atmosphere -------------------------------------------------
  static const skyHigh = Color(0xFF4C9FD0);
  static const sky = Color(0xFF7CBEE4);
  static const skySoft = Color(0xFFA9D8F0);
  static const skyHaze = Color(0xFFE1F2FC);

  // --- Landscape: forest and meadow (illustration only) -------------------
  static const forestDeep = Color(0xFF24522E);
  static const forest = Color(0xFF2F6B3A);
  static const forestLight = Color(0xFF3F7D4E);
  static const leaf = Color(0xFF4C9A6A);
  static const leafLight = Color(0xFF6E9E6B);
  static const meadow = Color(0xFF8FCB7C);
  static const meadowLight = Color(0xFFA8C6A1);
  static const meadowFar = Color(0xFFB4CBB8);

  // --- Water --------------------------------------------------------------
  static const water = Color(0xFF6FB3D2);
  static const waterDeep = Color(0xFF4E9CC0);
  static const waterLight = Color(0xFF9BD3E8);

  // --- Paper, surfaces and borders ---------------------------------------
  /// The main page background: a warm storybook cream, never pure grey.
  ///
  /// The reference design sits on paper rather than on a cool blue screen;
  /// the illustrations provide the blue, so the page stays warm and calm.
  static const canvas = Color(0xFFFFFBF3);

  /// Explicit alias for the warm page colour, used by the reference widgets.
  static const paper = Color(0xFFFFFBF3);

  /// A deeper cream for the areas that should feel like a page inside a page.
  static const paperDeep = Color(0xFFFFF0D8);

  /// The thin warm edge used on the reference-style cards and rows.
  static const warmBorder = Color(0xFFE9DFCA);
  static const warmBorderStrong = Color(0xFFD9CAA8);

  // --- Bright accents from the reference artwork --------------------------
  static const sunny = Color(0xFFF7C948);
  static const sunnySoft = Color(0xFFFFF3C4);

  /// Text that sits on a golden button.
  static const sunnyInk = Color(0xFF6B4A0C);

  static const leafGreen = Color(0xFF3FA34D);
  static const mintSoft = Color(0xFFE4F6E7);
  static const skyBlueSoft = Color(0xFFE6F1FC);
  static const lilacSoft = Color(0xFFF1EAFB);
  static const peachSoft = Color(0xFFFDEBE4);
  static const roseSoft = Color(0xFFFDE7EE);
  static const butterSoft = Color(0xFFFFF6D8);
  static const tealSoft = Color(0xFFE3F6F4);

  /// A raised sheet, card or dialog.
  static const surface = Color(0xFFFFFFFF);

  /// A quiet sheet inside a page: headers, chips and secondary panels.
  static const surfaceMuted = Color(0xFFF4FAFE);

  /// A recessed area such as a progress track or an inset panel.
  static const surfaceSunken = Color(0xFFDCEBF7);

  /// Legacy name for [surfaceMuted]. Kept because many screens still read it.
  static const cream = surfaceMuted;

  /// Legacy name for [surface]. Kept because many screens still read it.
  static const card = surface;

  /// Legacy name for [surfaceSunken]. Kept because many screens still read it.
  static const parchment = surfaceSunken;

  static const border = Color(0xFFE9DFCA);
  static const borderStrong = Color(0xFFD9CAA8);

  // --- Earth and stone (landscape only) ----------------------------------
  static const bark = Color(0xFF7B4B2E);
  static const barkDark = Color(0xFF5E3A22);
  static const soil = Color(0xFF9C7B4F);
  static const soilDark = Color(0xFF7A5C38);
  static const stone = Color(0xFFB6AE9C);
  static const stoneDark = Color(0xFF8C8574);

  // --- Gold (paths, stars, rewards) --------------------------------------
  static const gold = Color(0xFFE9C46A);
  static const goldBright = Color(0xFFF2C14E);
  static const goldSoft = Color(0xFFFFE08A);
  static const goldDeep = Color(0xFFB8862A);

  // --- Ink and text -------------------------------------------------------
  static const ink = Color(0xFF1A3E5E);
  static const inkStrong = Color(0xFF0F2C47);
  static const inkSoft = Color(0xFF35597A);
  static const inkMuted = Color(0xFF4E6E8A);
  static const inkOnDark = Color(0xFFF5FAFF);

  /// Text that sits on a gold surface. Plain gold on gold is only about
  /// 2.5:1, which is unreadable for a child, so labels on gold use this.
  static const goldInk = Color(0xFF6E4A0C);

  /// Text that sits on a soft green surface.
  static const greenInk = Color(0xFF1E4A28);

  // --- Semantic states ----------------------------------------------------
  /// Completed level, correct answer.
  static const success = Color(0xFF2F6B3A);
  static const successSoft = Color(0xFFDCF3E4);

  /// Wrong answer / danger.
  static const danger = Color(0xFFB8442A);
  static const dangerSoft = Color(0xFFF7DDD4);

  /// Current, available level.
  static const current = Color(0xFF2C7DB8);

  /// Locked level - muted but still attractive.
  static const locked = Color(0xFF4F6174);
  static const lockedSoft = Color(0xFFD7E2EC);

  /// Journey strip: finished / current / waiting / unavailable.
  static const journeyDone = Color(0xFF2F6B3A);
  static const journeyCurrent = primary;
  static const journeyWaiting = Color(0xFF5B7186);
  static const journeyUnavailable = Color(0xFF8FA0B2);

  // --- Primary-action aliases --------------------------------------------
  //
  // Older screens call the primary action "teal". The token is retained as an
  // alias so those screens inherit the blue system without a risky rename.
  // New code should use [primary], [primaryDeep], [primaryLight] and
  // [primaryInk] directly.
  static const teal = primary;
  static const tealDeep = primaryDeep;
  static const tealLight = primaryLight;
  static const tealInk = primaryInk;

  // --- Accents ------------------------------------------------------------
  static const coral = Color(0xFFD9603F);
  static const coralSoft = Color(0xFFE98A74);
  static const violet = Color(0xFF6B5B95);
}

/// Type scale. Baloo2 for display and headings, Nunito for reading text.
abstract final class QTalesType {
  static const display = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w800,
    fontSize: 34,
    height: 1.1,
    letterSpacing: 0.2,
  );

  static const headline = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w800,
    fontSize: 24,
    height: 1.2,
  );

  static const title = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w700,
    fontSize: 19,
    height: 1.25,
  );

  static const titleSmall = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 1.25,
  );

  static const body = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w500,
  );

  static const bodySmall = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w500,
  );

  /// Long-form story text. The extra line height is deliberate: it keeps a
  /// Grade 4 reader on the same line and gives the eye a calm return path.
  static const reading = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 17,
    height: 1.6,
    fontWeight: FontWeight.w500,
  );

  static const label = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w700,
    fontSize: 13,
    height: 1.2,
  );

  static const button = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 1.2,
  );

  static const caption = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );

  /// Small all-caps labels above headings.
  static const overline = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.2,
  );

  /// Question text in activities and games.
  static const question = TextStyle(
    fontFamily: 'Baloo2',
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 1.3,
  );
}

/// Spacing scale (4 pt grid).
abstract final class QTalesSpace {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 28.0;
  static const xxxl = 40.0;
  static const huge = 56.0;
}

/// Corner radii.
abstract final class QTalesRadius {
  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 18.0;
  static const xl = 24.0;
  static const pill = 999.0;
}

/// Soft, directional shadows. One light direction for the whole app:
/// upper-left, so every shadow falls down and to the right.
abstract final class QTalesShadow {
  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x1F123A5A), blurRadius: 14, offset: Offset(0, 5)),
    BoxShadow(color: Color(0x0D123A5A), blurRadius: 3, offset: Offset(0, 1)),
  ];

  static const raised = <BoxShadow>[
    BoxShadow(color: Color(0x2B123A5A), blurRadius: 20, offset: Offset(0, 9)),
    BoxShadow(color: Color(0x14123A5A), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const pressed = <BoxShadow>[
    BoxShadow(color: Color(0x1F123A5A), blurRadius: 4, offset: Offset(0, 1)),
  ];

  /// A soft coloured halo used behind the current location or a reward.
  static const glow = <BoxShadow>[
    BoxShadow(color: Color(0x33E9C46A), blurRadius: 18, spreadRadius: 2),
  ];
}

/// Named elevation layers. Screens may pick a layer, never invent a shadow.
abstract final class QTalesElevation {
  static const flat = <BoxShadow>[];
  static const card = QTalesShadow.card;
  static const raised = QTalesShadow.raised;
  static const pressed = QTalesShadow.pressed;
}

/// Motion tokens: one vocabulary of durations and curves for the whole app.
abstract final class QTalesMotion {
  static const instant = Duration(milliseconds: 120);
  static const quick = Duration(milliseconds: 180);
  static const standard = Duration(milliseconds: 240);
  static const page = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 400);
  static const reveal = Duration(milliseconds: 900);

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const emphasized = Curves.easeOutBack;
  static const gentle = Curves.easeInOutSine;
}

/// Shared geometry for the illustrated surfaces.
abstract final class QTalesMetrics {
  static const borderWidth = 1.4;
  static const touchTarget = 48.0;
  static const pagePadding = QTalesSpace.lg;

  /// Long text is capped so a tablet does not produce 120-character lines.
  static const maxReadingWidth = 640.0;
  static const maxContentWidth = 760.0;
}

/// Responsive rules. Phones are the target; tablets should simply breathe.
abstract final class QTalesBreakpoints {
  static const compact = 0.0;
  static const medium = 600.0;
  static const expanded = 900.0;

  static bool isCompact(double width) => width < medium;
  static bool isExpanded(double width) => width >= expanded;
}
