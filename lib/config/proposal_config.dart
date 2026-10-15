import 'package:flutter/material.dart';

/// Everything personal about Mission Cupid lives in this file.
///
/// Edit the values in [missionConfig] below — you never need to touch the
/// game logic. Every optional field can be left as `null` / empty and the
/// game simply skips it.
///
/// Asset paths (photos, music) must also be listed in `pubspec.yaml`. The
/// `assets/images/` folder is already registered, so dropping a file in there
/// and referencing it as `'assets/images/your_photo.jpg'` is enough.
/// Music files go in `assets/sounds/`.
class ProposalConfig {
  const ProposalConfig({
    this.herName,
    this.myName,
    this.question = 'Will you be my girlfriend? ❤️',
    this.personalMessage =
        'I promise to make you laugh, support you, annoy you just enough, '
        'and keep choosing you every day.',
    this.sharedMemories = const [],
    this.photos = const [],
    this.accentColor,
    this.secondaryAccentColor,
    this.revealMusicAsset,
    this.yesButtonLabel = 'YES, ABSOLUTELY ❤️',
    this.momentButtonLabel = 'I NEED A MOMENT 🥹',
    this.successTitle = 'WAIT… SHE SAID YES?! 😭❤️',
    this.achievementText = 'New achievement unlocked: Her boyfriend.',
  });

  /// Her name or nickname. Used only in the finale (never earlier, so the
  /// surprise stays a surprise). Example: `'Sam'`.
  final String? herName;

  /// Your name or nickname, used to sign the success screen. Example: `'Alex'`.
  final String? myName;

  /// The big question on the proposal screen.
  final String question;

  /// Your promise / personal note shown on the success screen.
  final String personalMessage;

  /// Optional short memories shown one at a time during the reveal, right
  /// before "Because there's something I've wanted to tell you."
  /// Keep them short, e.g. `'That rainy day at the bookshop.'`
  final List<String> sharedMemories;

  /// Optional photo asset paths shown as polaroids on the success screen.
  /// Missing or broken files are hidden automatically.
  final List<String> photos;

  /// Optional favourite colour used to tint the romantic finale.
  final Color? accentColor;

  /// Optional second favourite colour, blended into the finale glow.
  final Color? secondaryAccentColor;

  /// Optional gentle music played (looped, quietly) from the plot twist
  /// onwards, e.g. `'sounds/our_song.mp3'` (path relative to `assets/`).
  final String? revealMusicAsset;

  final String yesButtonLabel;
  final String momentButtonLabel;
  final String successTitle;
  final String achievementText;

  /// The question, personalised with her name when one is set.
  String get personalizedQuestion {
    final name = herName?.trim();
    if (name == null || name.isEmpty) return question;
    return '$name,\n$question';
  }
}

/// ✏️ Edit me.
const ProposalConfig missionConfig = ProposalConfig(
  herName: null, // e.g. 'Sam'
  myName: null, // e.g. 'Alex'
  sharedMemories: [
    // 'The first time you laughed at my terrible joke.',
  ],
  photos: [
    // 'assets/images/us.jpg',
  ],
  accentColor: null, // e.g. Color(0xFFE8A0BF)
  secondaryAccentColor: null,
  revealMusicAsset: null, // e.g. 'sounds/our_song.mp3'
);
