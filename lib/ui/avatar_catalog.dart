import 'package:flutter/material.dart';

import '../models/app_models.dart';

/// One selectable avatar option: a stable save id plus a child-friendly label.
///
/// The ids are part of the save format and must never change. Labels are free
/// to change at any time.
class AvatarOption {
  final String id;
  final String label;
  const AvatarOption(this.id, this.label);
}

/// Single source of truth for avatar ids, labels, swatches and safe fallbacks.
///
/// Both the editor and the renderer read from here, so a new option only has
/// to be added once. Unknown ids (for example from a hand-edited save) resolve
/// to the same defaults the save loader uses.
abstract final class AvatarCatalog {
  static const skins = <AvatarOption>[
    AvatarOption('s1', 'Rose Beige'),
    AvatarOption('s2', 'Warm Sand'),
    AvatarOption('s3', 'Golden Amber'),
    AvatarOption('s4', 'Rich Cocoa'),
    AvatarOption('s5', 'Deep Espresso'),
  ];

  static const hairStyles = <AvatarOption>[
    AvatarOption('short', 'Short'),
    AvatarOption('spiky', 'Spiky'),
    AvatarOption('long', 'Long'),
    AvatarOption('braids', 'Braids'),
    AvatarOption('curly', 'Curly'),
  ];

  static const hairColorOptions = <AvatarOption>[
    AvatarOption('h1', 'Midnight'),
    AvatarOption('h2', 'Chocolate'),
    AvatarOption('h3', 'Chestnut'),
    AvatarOption('h4', 'Honey'),
    AvatarOption('h5', 'Golden Wheat'),
    AvatarOption('h6', 'Auburn'),
  ];

  static const outfits = <AvatarOption>[
    AvatarOption('c1', 'River Tee'),
    AvatarOption('c2', 'Forest Hoodie'),
    AvatarOption('c3', 'Sunset Shirt'),
    AvatarOption('c4', 'Plum Pinafore'),
    AvatarOption('c5', 'Trail Jacket'),
    AvatarOption('c6', 'Teal Polo'),
  ];

  static const accessories = <AvatarOption>[
    AvatarOption('none', 'None'),
    AvatarOption('cap', 'Explorer Cap'),
    AvatarOption('star_pin', 'Star Pin'),
    AvatarOption('glasses', 'Glasses'),
    AvatarOption('bow', 'Coral Bow'),
  ];

  static const skinColors = <String, Color>{
    's1': Color(0xFFF8D8BC),
    's2': Color(0xFFEDBE95),
    's3': Color(0xFFD99C6B),
    's4': Color(0xFFAA6E49),
    's5': Color(0xFF74482F),
  };

  static const hairColors = <String, Color>{
    'h1': Color(0xFF241A14),
    'h2': Color(0xFF4A2E1F),
    'h3': Color(0xFF7A4A2A),
    'h4': Color(0xFFB97835),
    'h5': Color(0xFFD9B06A),
    'h6': Color(0xFF8C3F2F),
  };

  static const outfitColors = <String, Color>{
    'c1': Color(0xFF3A7CA5),
    'c2': Color(0xFF3F8A5E),
    'c3': Color(0xFFC26A45),
    'c4': Color(0xFF76518F),
    'c5': Color(0xFFC8963E),
    'c6': Color(0xFF2F7F79),
  };

  static const defaultSkin = 's3';
  static const defaultHairStyle = 'short';
  static const defaultHairColor = 'h2';
  static const defaultOutfit = 'c1';
  static const defaultAccessory = 'none';

  static String safeSkin(String id) =>
      skinColors.containsKey(id) ? id : defaultSkin;
  static String safeHairStyle(String id) =>
      hairStyles.any((o) => o.id == id) ? id : defaultHairStyle;
  static String safeHairColor(String id) =>
      hairColors.containsKey(id) ? id : defaultHairColor;
  static String safeOutfit(String id) =>
      outfitColors.containsKey(id) ? id : defaultOutfit;
  static String safeAccessory(String id) =>
      accessories.any((o) => o.id == id) ? id : defaultAccessory;

  static String labelOf(List<AvatarOption> options, String id) {
    for (final o in options) {
      if (o.id == id) return o.label;
    }
    return id;
  }

  static Avatar sanitize(Avatar avatar) => Avatar(
    gender: avatar.gender,
    skin: safeSkin(avatar.skin),
    hairStyle: safeHairStyle(avatar.hairStyle),
    hairColor: safeHairColor(avatar.hairColor),
    outfit: safeOutfit(avatar.outfit),
    accessory: safeAccessory(avatar.accessory),
  );
}
