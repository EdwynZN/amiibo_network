import 'dart:io';

import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('assets_icons assets test', () {
    expect(File(NetworkIcons.amiiboImageUnavailable).existsSync(), isTrue);
    expect(File(NetworkIcons.amiiboSilhouetteInkling).existsSync(), isTrue);
    expect(File(NetworkIcons.amiiboSilhouetteKirby).existsSync(), isTrue);
    expect(File(NetworkIcons.amiiboSilhouetteMario).existsSync(), isTrue);
    expect(File(NetworkIcons.amiiboSilhouettePikachu).existsSync(), isTrue);
    expect(File(NetworkIcons.amiiboSilhouetteSamus).existsSync(), isTrue);
    expect(File(NetworkIcons.amiiboSilhouetteZelda).existsSync(), isTrue);
    expect(File(NetworkIcons.au).existsSync(), isTrue);
    expect(File(NetworkIcons.dsPlatform).existsSync(), isTrue);
    expect(File(NetworkIcons.eu).existsSync(), isTrue);
    expect(File(NetworkIcons.iconApp).existsSync(), isTrue);
    expect(File(NetworkIcons.jp).existsSync(), isTrue);
    expect(File(NetworkIcons.koFiIcon).existsSync(), isTrue);
    expect(File(NetworkIcons.na).existsSync(), isTrue);
    expect(File(NetworkIcons.switchPlatform).existsSync(), isTrue);
    expect(File(NetworkIcons.wiiUPlatform).existsSync(), isTrue);
    expect(File(NetworkIcons.all).existsSync(), isTrue);
    expect(File(NetworkIcons.amazon).existsSync(), isTrue);
    expect(File(NetworkIcons.cards).existsSync(), isTrue);
    expect(File(NetworkIcons.custom).existsSync(), isTrue);
    expect(File(NetworkIcons.fileExport).existsSync(), isTrue);
    expect(File(NetworkIcons.fileImport).existsSync(), isTrue);
    expect(File(NetworkIcons.github).existsSync(), isTrue);
    expect(File(NetworkIcons.jpg).existsSync(), isTrue);
    expect(File(NetworkIcons.lock).existsSync(), isTrue);
    expect(File(NetworkIcons.lockedBox).existsSync(), isTrue);
    expect(File(NetworkIcons.lockedBoxSelected).existsSync(), isTrue);
    expect(File(NetworkIcons.openBox).existsSync(), isTrue);
    expect(File(NetworkIcons.openBoxSelected).existsSync(), isTrue);
    expect(File(NetworkIcons.settings).existsSync(), isTrue);
    expect(File(NetworkIcons.unlock).existsSync(), isTrue);
  });
}
