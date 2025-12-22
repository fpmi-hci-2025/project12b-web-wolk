import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yazich_ok/data/models/flash_card.dart';
import 'package:yazich_ok/data/models/word_group.dart';
import 'package:yazich_ok/domain/repositories/network_repository.dart';
import 'package:yazich_ok/presentation/flashcards/cubit/flashcards_cubit.dart';
import 'package:yazich_ok/presentation/flashcards/cubit/flashcards_state.dart';

class MockNetworkRepository extends Mock implements NetworkRepository {}

void main() {
  group('FlashCardsCubit', () {
    late MockNetworkRepository mockNetworkRepository;
    late FlashCardsCubit cubit;

    setUp(() {
      mockNetworkRepository = MockNetworkRepository();
      cubit = FlashCardsCubit(mockNetworkRepository);
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is FlashCardsInitial', () {
      expect(cubit.state, const FlashCardsInitial());
    });

    group('loadGroups', () {
      final testGroups = [
        WordGroup(
          id: '1',
          title: 'Travel',
          words: [
            FlashCard(
              id: 'w1',
              word: 'luggage',
              transcription: 'ˈlʌɡ.ɪdʒ',
              translation: 'багаж',
            ),
          ],
        ),
        WordGroup(
          id: '2',
          title: 'Cafe',
          words: [],
        ),
      ];

      blocTest<FlashCardsCubit, FlashCardsState>(
        'emits [FlashCardsLoading, FlashCardsLoaded] when successful',
        build: () {
          when(() => mockNetworkRepository.getFlashcardGroups())
              .thenAnswer((_) async => testGroups);
          return cubit;
        },
        act: (cubit) => cubit.loadGroups(),
        expect: () => [
          const FlashCardsLoading(),
          FlashCardsLoaded(testGroups),
        ],
        verify: (_) {
          verify(() => mockNetworkRepository.getFlashcardGroups()).called(1);
        },
      );

      blocTest<FlashCardsCubit, FlashCardsState>(
        'emits [FlashCardsLoading, FlashCardsError] when fails',
        build: () {
          when(() => mockNetworkRepository.getFlashcardGroups())
              .thenThrow(Exception('Network error'));
          return cubit;
        },
        act: (cubit) => cubit.loadGroups(),
        expect: () => [
          const FlashCardsLoading(),
          isA<FlashCardsError>()
              .having((s) => s.message, 'message', contains('Network error')),
        ],
      );
    });

    group('addGroup', () {
    });

    group('addWord', () {
    });

    group('deleteGroup', () {
    });

    group('deleteWord', () {
    });

    group('getWordsForGroup', () {
      const groupId = '1';
      final testWords = [
        FlashCard(
          id: 'w1',
          word: 'luggage',
          transcription: 'ˈlʌɡ.ɪdʒ',
          translation: 'багаж',
        ),
      ];

      test('returns words for group when successful', () async {
        when(() => mockNetworkRepository.getWordsForGroup(groupId))
            .thenAnswer((_) async => testWords);

        final result = await cubit.getWordsForGroup(groupId);

        expect(result, testWords);
        verify(() => mockNetworkRepository.getWordsForGroup(groupId)).called(1);
      });

    });
  });
}
