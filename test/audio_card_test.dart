import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musicpod/common/theme/app_dimens.dart';
import 'package:musicpod/common/theme/app_layout.dart';
import 'package:musicpod/common/view/audio_card.dart';
import 'package:musicpod/common/view/audio_card_bottom.dart';

void main() {
  testWidgets(
    'AudioCard stays 1:1 square across mobile and desktop grids without overflow',
    (tester) async {
      for (final delegate in [
        AppLayout.mobileAudioCardGridDelegate,
        AppLayout.desktopAudioCardGridDelegate,
      ]) {
        for (final screenWidth in [320.0, 360.0, 390.0, 412.0, 600.0, 1200.0]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: screenWidth,
                  height: 800,
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: AppLayout.gridPadding,
                        sliver: SliverGrid.builder(
                          itemCount: 3,
                          gridDelegate: delegate,
                          itemBuilder: (_, index) => AudioCard(
                            key: ValueKey('card_$index'),
                            image: const ColoredBox(
                              key: ValueKey('img'),
                              color: Colors.red,
                            ),
                            bottom: const AudioCardBottom(text: 'Test Item'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pump();

          final clipSize = tester.getSize(find.byType(ClipRRect).first);
          final imgSize = tester.getSize(
            find.byKey(const ValueKey('img')).first,
          );
          expect(
            clipSize.width,
            closeTo(clipSize.height, 0.01),
            reason:
                'ClipRRect not square at screenWidth=$screenWidth: $clipSize',
          );
          expect(
            imgSize.width,
            closeTo(imgSize.height, 0.01),
            reason: 'Image not square at screenWidth=$screenWidth: $imgSize',
          );
        }
      }
    },
  );

  testWidgets('AudioCard stays 1:1 square in horizontal carousel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height:
                A.audioCardDimension + A.audioCardBottomHeight + A.smallSpacing,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                SizedBox(
                  width: A.audioCardDimension,
                  child: AudioCard(
                    image: ColoredBox(key: ValueKey('img'), color: Colors.blue),
                    bottom: AudioCardBottom(text: 'Carousel Item'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final clipSize = tester.getSize(find.byType(ClipRRect).first);
    expect(clipSize.width, closeTo(clipSize.height, 0.01));
  });
}
