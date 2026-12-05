import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:leancode_hooks/leancode_hooks.dart';
import 'package:radioaktywne/components/ra_appbar.dart';
import 'package:radioaktywne/components/ra_bottom_navigation_bar.dart';
import 'package:radioaktywne/components/ra_burger_menu.dart';
import 'package:radioaktywne/components/ra_player/ra_player_handler.dart';
import 'package:radioaktywne/components/ra_player/ra_player_recources.dart';
import 'package:radioaktywne/components/ra_player/ra_player_widget.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/state/audio_handler_cubit.dart';

/// Represents the part of the UI that stays unchanged
/// on navigation: appbar, bottom navigation bar,
/// the drawer and the player.
class RaNavigationShell extends HookWidget {
  RaNavigationShell({
    super.key,
    required this.child,
    required this.state,
  });

  /// The other widgets in the application,
  /// usually - the pages.
  final Widget child;

  /// Internal state of the [GoRouter] for
  /// determining e.g. the currently selected
  /// page.
  final GoRouterState state;

  static bool _isPlaying = false;

  final _scaffoldKey = GlobalKey<ScaffoldState>(debugLabel: 'Inner scaffold');

  @override
  Widget build(BuildContext context) {
    final burgerMenuIconController = useAnimationController(
      duration: const Duration(milliseconds: 450),
      reverseDuration: const Duration(milliseconds: 250),
    );

    return BlocProvider(
      create: (_) =>
          AudioHandlerCubit(initialMedia: getInitialRadioMediaItem(context)),
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle(
          systemNavigationBarColor: context.colors.backgroundDark,
          statusBarColor: context.colors.backgroundDark,
        ),
        child: BlocBuilder<AudioHandlerCubit, RaPlayerHandler>(
            builder: (context, audioHandler) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (audioHandler.playerKind.value == PlayerKind.page) {
                audioHandler.playerKind.value = PlayerKind.widget;
              } else {
                SystemNavigator.pop();
              }
              // TODO: suggested exit dialog
              // else {
              //   await showAdaptiveDialog<bool>(
              //     context: context,
              //     builder: (context) => AlertDialog.adaptive(
              //       title: Text(
              //         'Czy na pewno chcesz wyjść?',
              //         style: context.textStyles.textMedium.copyWith(
              //           color: context.colors.backgroundDark,
              //         ),
              //       ),
              //       backgroundColor: context.colors.backgroundLightSecondary,
              //       actions: [
              //         TextButton(
              //           onPressed: () {
              //             Navigator.of(context).pop();
              //             SystemNavigator.pop();
              //           },
              //           child:
              //               Text('Tak', style: context.textStyles.textMediumGreen),
              //         ),
              //         TextButton(
              //           onPressed: Navigator.of(context).pop,
              //           child:
              //               Text('Nie', style: context.textStyles.textMediumGreen),
              //         ),
              //       ],
              //     ),
              //   );
              // }
            },
            child: Scaffold(
              appBar: RaAppBar(
                height: 75,
                icon: Icon(
                  Icons.menu,
                  color: context.colors.highlightGreen,
                  size: 32,
                  semanticLabel: 'RA AppBar menu button',
                ),
                bottomSize: 5,
                mainColor: context.colors.backgroundDark,
                accentColor: context.colors.highlightGreen,
                iconButton: IconButton(
                  onPressed: () =>
                      _scaffoldKey.currentState?.isEndDrawerOpen ?? false
                          ? _scaffoldKey.currentState?.closeEndDrawer()
                          : _scaffoldKey.currentState?.openEndDrawer(),
                  icon: AnimatedIcon(
                    icon: AnimatedIcons.menu_close,
                    progress: burgerMenuIconController,
                    color: context.colors.highlightGreen,
                    size: 32,
                    semanticLabel: 'RA AppBar menu button',
                  ),
                ),
                text: context.l10n.appName.split(' ').join('\n'),
                iconPath: 'assets/RA_logo/RA_logo.svg',
                titlePadding:
                    const EdgeInsets.only(left: 4, top: 8, bottom: 16),
                imageHeight: 40,
              ),
              body: SafeArea(
                child: Scaffold(
                  key: _scaffoldKey,
                  backgroundColor: Colors.transparent,
                  drawerScrimColor: context.colors.drawerBackgroundOverlay,
                  onEndDrawerChanged: (isOpened) => isOpened
                      ? burgerMenuIconController.forward()
                      : burgerMenuIconController.reverse(),
                  endDrawer: RaBurgerMenu(
                    currentPath: state.fullPath!,
                    onNavigate: burgerMenuIconController.reverse,
                  ),
                  body: child,
                  resizeToAvoidBottomInset: false,
                ),
              ),
              bottomNavigationBar: ValueListenableBuilder<PlayerKind>(
                valueListenable: audioHandler.playerKind,
                builder: (context, playerKind, child) {
                  return RaBottomNavigationBar(
                    currentPath: state.fullPath!,
                    onNavigate: burgerMenuIconController.reverse,
                    height: switch (playerKind) {
                      PlayerKind.widget => 60,
                      PlayerKind.page => 0,
                    },
                  );
                },
              ),
              bottomSheet: StreamBuilder(
                stream: audioHandler.playing,
                builder: (context, snapshot) {
                  if (!_isPlaying) {
                    _isPlaying = snapshot.data ?? false;
                  }
                  return ValueListenableBuilder<MediaKind>(
                    valueListenable: audioHandler.mediaKind,
                    builder: (context, mediaKind, _) {
                      return RaPlayerWidget(isPlaying: _isPlaying);
                    },
                  );
                },
              ),
              resizeToAvoidBottomInset: false,
            ),
          );
        }),
      ),
    );
  }
}
