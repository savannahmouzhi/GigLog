import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giglog/main.dart';
import 'package:giglog/repositories/post_repository.dart';
import 'package:giglog/screens/concert_journal_screen.dart';
import 'package:giglog/screens/create_post_screen.dart';
import 'package:giglog/screens/login_screen.dart';
import 'package:giglog/screens/main_shell.dart';
import 'package:giglog/screens/register_screen.dart';
import 'package:giglog/services/photo_picker_service.dart';
import 'package:giglog/state/giglog_state.dart';

class _FakePhotoPickerService implements PhotoPickerService {
  _FakePhotoPickerService(this.results);

  final List<PhotoPickResult> results;
  int _index = 0;

  @override
  Future<PhotoPickResult> pickFromGallery() async {
    if (_index >= results.length) {
      return const PhotoPickResult.cancelled();
    }
    return results[_index++];
  }
}

void main() {
  void useMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('Splash transitions to Login screen', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const GigLogApp());
    expect(find.text('GIGLOG'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Step back into the crowd.'), findsOneWidget);
  });

  testWidgets('Login demo flow navigates across all 5 MainShell tabs',
      (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const GigLogApp(home: LoginScreen()));

    final demoBtn = find.text('Continue as Demo Listener');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();

    expect(find.text('Live Crowd Feed'), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Discover Shows'), findsOneWidget);

    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();
    expect(find.text('SAVED RADAR'), findsOneWidget);

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Concert Archive'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Live Sound DNA'), findsOneWidget);
  });

  testWidgets('Register screen renders cleanly', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const GigLogApp(home: RegisterScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Build your live music passport.'), findsOneWidget);
  });

  testWidgets('Concert Details opens from Home spotlight card', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const GigLogApp(home: MainShell()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Spotlight Shows'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, -280),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Show').first);
    await tester.pumpAndSettle();
    expect(find.text('ABOUT THE NIGHT'), findsOneWidget);
  });

  testWidgets('Concert Journal screen and editor render cleanly',
      (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(
      const GigLogApp(home: ConcertJournalScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Concert Journal'), findsOneWidget);

    await tester.tap(find.text('New Entry'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a Concert to Log'), findsOneWidget);
  });

  testWidgets(
      'CreatePostScreen validates empty photo/caption and handles permission error',
      (tester) async {
    useMobileViewport(tester);
    final state = GigLogState(
      photoPickerService: _FakePhotoPickerService([
        const PhotoPickResult.cancelled(),
        const PhotoPickResult.permissionDenied(
          'Photo library access was denied.',
        ),
      ]),
      postRepository: LocalMockPostRepository(simulatedDelay: Duration.zero),
    );
    addTearDown(state.dispose);

    await tester.pumpWidget(
      GigLogApp(
        state: state,
        home: const CreatePostScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Share Post with missing image & empty caption.
    final shareBtn = find.text('Share Post');
    await tester.ensureVisible(shareBtn);
    await tester.tap(shareBtn);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Please select a concert photo from your gallery before posting.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Please write a caption for your concert photo'),
      findsOneWidget,
    );

    // Cancelled pick keeps empty state quietly.
    await tester.ensureVisible(find.text('Add Concert Photo'));
    await tester.tap(find.text('Add Concert Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Add Concert Photo'), findsOneWidget);

    // Permission denied surfaces friendly inline message.
    await tester.tap(find.text('Add Concert Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Photo library access was denied.'), findsOneWidget);
  });

  testWidgets(
      'CreatePostScreen handles upload failure and prepends new post on success',
      (tester) async {
    useMobileViewport(tester);
    final repo = LocalMockPostRepository(
      simulatedDelay: const Duration(milliseconds: 50),
      shouldSimulateFailure: true,
    );
    final state = GigLogState(
      photoPickerService: _FakePhotoPickerService([
        const PhotoPickResult.picked('/tmp/mock_concert_1.jpg'),
        const PhotoPickResult.picked('/tmp/mock_concert_2.jpg'),
      ]),
      postRepository: repo,
    );
    addTearDown(state.dispose);

    await tester.pumpWidget(
      GigLogApp(
        state: state,
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Create Post screen from Home header button.
    await tester.tap(find.byTooltip('Create Post'));
    await tester.pumpAndSettle();
    expect(find.text('New Post'), findsOneWidget);

    // Pick photo, test Remove then Replace.
    await tester.tap(find.text('Add Concert Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Replace'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Add Concert Photo'), findsOneWidget);

    await tester.tap(find.text('Add Concert Photo'));
    await tester.pumpAndSettle();

    // Enter caption and tag concert.
    await tester.enterText(
      find.byType(TextFormField),
      'Unbelievable purple laser drop during the encore!',
    );
    await tester.ensureVisible(find.text('Kiasmos & Nils'));
    await tester.tap(find.text('Kiasmos & Nils'));
    await tester.pumpAndSettle();

    // First attempt fails upload cleanly.
    final shareBtn = find.text('Share Post');
    await tester.ensureVisible(shareBtn);
    await tester.tap(shareBtn);
    await tester.pumpAndSettle();
    expect(
      find.text('Could not upload photo right now. Please try again.'),
      findsOneWidget,
    );

    // Second attempt succeeds and returns to Home feed with post at top.
    repo.shouldSimulateFailure = false;
    await tester.ensureVisible(shareBtn);
    await tester.tap(shareBtn);
    await tester.pumpAndSettle();

    expect(find.text('Live Crowd Feed'), findsOneWidget);
    expect(
      find.text('Unbelievable purple laser drop during the encore!'),
      findsOneWidget,
    );
    expect(state.posts.first.caption,
        'Unbelievable purple laser drop during the encore!');
    expect(state.posts.first.taggedConcertArtist, 'Kiasmos & Nils');
  });
}
