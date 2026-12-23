import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/app/router.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/data/token_storage.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

class _Demo extends DemoModeNotifier {
  @override
  bool build() => false;
  @override
  Future<void> enter() async => state = true;
  @override
  Future<void> exit() async => state = false;
}

class _Tokens extends TokenStorage {
  _Tokens([this._access]);

  String? _access;
  late String? _refresh = _access;
  Map<String, dynamic>? _user;
  Completer<void>? slowSave;
  @override
  Map<String, dynamic>? get userData => _user;
  @override
  String? get accessToken => _access;
  @override
  String? get refreshToken => _refresh;
  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await slowSave?.future;
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> saveUserData(Map<String, dynamic> userData) async => _user = userData;
  @override
  Future<void> clear() async => _access = _refresh = null;
}

/// The real router and the real sign-in code against a scripted server.
void main() {
  late void Function(RequestOptions, RequestInterceptorHandler) answer;
  late List<RequestOptions> sent;
  late _Tokens tokens;

  setUp(() => tokens = _Tokens());

  void ok(RequestOptions o, RequestInterceptorHandler h) => h.resolve(
    Response(
      requestOptions: o,
      statusCode: 200,
      data: {
        'user': {
          'id': 'u',
          'email': 'a@x.id',
          'username': 'tomorrow',
          'avatar_url': null,
          'created_at': '2025-06-10T00:00:00.000Z',
        },
        'accessToken': 'a',
        'refreshToken': 'r',
      },
    ),
  );

  void refuse(RequestOptions o, RequestInterceptorHandler h, int status, Object? data) => h.reject(
    DioException.badResponse(
      statusCode: status,
      requestOptions: o,
      response: Response(requestOptions: o, statusCode: status, data: data),
    ),
  );

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    double textScale = 1,
    Size? size,
    Future<void> Function(ProviderContainer)? prepare,
  }) async {
    tester.view.physicalSize = (size ?? const Size(411, 914)) * 2.625;
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    sent = [];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            if (!o.path.startsWith('/auth')) {
              return h.resolve(Response(requestOptions: o, statusCode: 200, data: []));
            }
            sent.add(o);
            answer(o, h);
          },
        ),
      );
    final container = ProviderContainer.test(
      overrides: [
        dioProvider.overrideWithValue(dio),
        demoModeProvider.overrideWith(_Demo.new),
        tokenStorageProvider.overrideWithValue(tokens),
        photoSchemeProvider.overrideWith((ref, key) async => null),
      ],
    );
    await prepare?.call(container);
    await container.read(authProvider.notifier).checkAuth();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) =>
              MaterialApp.router(theme: AppTheme.light, routerConfig: ref.watch(routerProvider)),
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder button(String label) => find.widgetWithText(FilledButton, label);

  Future<void> openLogin(WidgetTester tester) async {
    await tester.tap(find.text('Masuk'));
    await settle(tester);
  }

  testWidgets('a refused sign-in keeps the form and says why', (tester) async {
    answer = (o, h) => refuse(o, h, 401, {'error': 'Email atau kata sandi salah'});
    await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'salah123');
    await tester.tap(button('Masuk'));
    await settle(tester);

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    expect(find.text('a@x.id'), findsOneWidget);
    expect(find.text('salah123'), findsOneWidget);
  });

  testWidgets('the message tells a lost connection from a broken server', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'x');

    answer = (o, h) => h.reject(DioException.connectionError(requestOptions: o, reason: 'x'));
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(find.textContaining('tidak bisa dihubungi'), findsOneWidget);

    answer = (o, h) => refuse(o, h, 502, '<html>Bad gateway</html>');
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(find.textContaining('Server sedang bermasalah'), findsOneWidget);
    expect(find.textContaining('tidak bisa dihubungi'), findsNothing);
  });

  testWidgets('a second tap while signing in sends nothing', (tester) async {
    final reply = Completer<void>();
    answer = (o, h) => reply.future.then((_) => ok(o, h));
    final c = await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'rahasia12');
    await tester.tap(button('Masuk'));
    await settle(tester);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await settle(tester);
    expect(sent, hasLength(1));

    reply.complete();
    await settle(tester);
    expect(c.read(authProvider).status, AuthStatus.authenticated);
  });

  testWidgets('signing in leaves the forms; signing out comes back to the first screen', (
    tester,
  ) async {
    answer = ok;
    final c = await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), ' a@x.id ');
    await tester.enterText(field('Kata sandi'), 'rahasia12');
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(sent.single.data['email'], 'a@x.id');
    expect(field('Email'), findsNothing);
    final router = c.read(routerProvider);
    expect(router.state.matchedLocation, '/home');

    router.goNamed('profile');
    await settle(tester);
    router.pushNamed('saved');
    await settle(tester);
    c.read(authProvider.notifier).sessionExpired();
    await settle(tester);

    expect(find.text('Coba tanpa akun'), findsOneWidget);
    expect(find.text(kSessionExpired), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('an app started with a saved session can sign out', (tester) async {
    answer = ok;
    tokens = _Tokens('a')
      .._user = {
        'id': 'u',
        'email': 'a@x.id',
        'username': 'tomorrow',
        'avatar_url': null,
        'created_at': '2025-06-10T00:00:00.000Z',
      };
    final c = await pumpApp(tester);
    await settle(tester);
    expect(c.read(routerProvider).state.matchedLocation, '/home');

    await c.read(authProvider.notifier).logout();
    await settle(tester);
    expect(find.text('Coba tanpa akun'), findsOneWidget);
  });

  testWidgets('an app started in demo can leave it', (tester) async {
    answer = ok;
    final c = await pumpApp(tester, prepare: (c) => c.read(demoModeProvider.notifier).enter());
    await settle(tester);
    expect(c.read(routerProvider).state.matchedLocation, '/home');

    await c.read(authProvider.notifier).logout();
    await settle(tester);
    expect(find.text('Coba tanpa akun'), findsOneWidget);
  });

  testWidgets('entering demo while a sign-in is being stored leaves no session', (tester) async {
    answer = ok;
    final slow = tokens.slowSave = Completer<void>();
    final c = await pumpApp(tester);
    final auth = c.read(authProvider.notifier);
    unawaited(auth.login(email: 'a@x.id', password: 'rahasia12'));
    await settle(tester);
    unawaited(auth.enterDemo());
    await settle(tester);
    slow.complete();
    await settle(tester);

    expect(tokens.accessToken, isNull);
    expect(c.read(authProvider).user!.username, isNot('tomorrow'));
    // The server is told that nobody will use the session it opened.
    expect(sent.map((o) => o.path), contains('/auth/logout'));
  });

  testWidgets('the keyboard sends the form once', (tester) async {
    final reply = Completer<void>();
    answer = (o, h) => reply.future.then((_) => ok(o, h));
    await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'rahasia12');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await tester.showKeyboard(field('Kata sandi'));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(sent, hasLength(1));
    reply.complete();
    await settle(tester);
  });

  testWidgets('a refused form puts the cursor where the mistake is', (tester) async {
    bool focused(String label) => tester
        .widget<EditableText>(
          find.descendant(of: field(label), matching: find.byType(EditableText)),
        )
        .focusNode
        .hasFocus;
    answer = (o, h) => refuse(o, h, 401, {'error': 'Email atau kata sandi salah'});
    await pumpApp(tester);
    await openLogin(tester);
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(focused('Email'), isTrue);

    await tester.enterText(field('Email'), 'a@x.id');
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(focused('Kata sandi'), isTrue);

    await tester.enterText(field('Kata sandi'), 'salah123');
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(focused('Kata sandi'), isTrue);
  });

  testWidgets('switching forms does not stack them', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await settle(tester);
    await tester.tap(find.byTooltip('Kembali'));
    await settle(tester);
    expect(find.text('Coba tanpa akun'), findsOneWidget);
  });

  testWidgets('a password shown on screen hides when the app leaves it', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();
    expect(find.byTooltip('Sembunyikan kata sandi'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byTooltip('Tampilkan kata sandi'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('wrong credentials are marked at the password until it is edited', (tester) async {
    answer = (o, h) => refuse(o, h, 401, {'error': 'Email atau kata sandi salah'});
    await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'salah123');
    await tester.tap(button('Masuk'));
    await settle(tester);
    expect(
      find.descendant(of: field('Kata sandi'), matching: find.text('Email atau kata sandi salah.')),
      findsOneWidget,
    );

    await tester.enterText(field('Kata sandi'), 'salah1234');
    await settle(tester);
    expect(find.text('Email atau kata sandi salah.'), findsNothing);
  });

  testWidgets('the sign-up form asks for what the server asks', (tester) async {
    answer = ok;
    await pumpApp(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await settle(tester);
    await tester.enterText(field('Nama pengguna'), 'ab');
    await tester.enterText(field('Email'), 'bukan-email');
    await tester.enterText(field('Kata sandi'), 'abcdef');
    await tester.tap(button('Daftar'));
    await settle(tester);

    expect(sent, isEmpty);
    expect(find.text('Minimal 3 karakter.'), findsOneWidget);
    expect(find.text('Email tidak valid.'), findsOneWidget);
    expect(find.text('Minimal 8 karakter, dengan huruf dan angka.'), findsOneWidget);

    await tester.enterText(field('Nama pengguna'), 'tomorrow');
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'rahasia12');
    await tester.tap(button('Daftar'));
    await settle(tester);
    expect(sent.single.path, '/auth/register');
  });

  testWidgets('an error of one form does not follow to the other', (tester) async {
    answer = (o, h) => refuse(o, h, 401, {'error': 'Email atau kata sandi salah'});
    await pumpApp(tester);
    await openLogin(tester);
    await tester.enterText(field('Email'), 'a@x.id');
    await tester.enterText(field('Kata sandi'), 'x');
    await tester.tap(button('Masuk'));
    await settle(tester);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await settle(tester);
    expect(find.text('Buat akun'), findsOneWidget);
    expect(find.textContaining('kata sandi salah'), findsNothing);
  });

  testWidgets('back leads from a form to the first screen', (tester) async {
    await pumpApp(tester);
    await openLogin(tester);
    await tester.tap(find.byTooltip('Kembali'));
    await settle(tester);
    expect(find.text('Coba tanpa akun'), findsOneWidget);
  });

  for (final (name, size) in [
    ('small', const Size(320, 640)),
    ('landscape', const Size(800, 360)),
  ]) {
    testWidgets('fits large text on a $name screen', (tester) async {
      await pumpApp(tester, textScale: 2, size: size);
      expect(tester.takeException(), isNull);
      for (final open in ['Masuk', 'Belum punya akun? Daftar']) {
        await tester.ensureVisible(find.text(open));
        await tester.tap(find.text(open));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: open);
        await tester.tap(find.byTooltip('Kembali'));
        await settle(tester);
      }
    });
  }
}
