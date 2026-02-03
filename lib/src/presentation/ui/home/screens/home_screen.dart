import 'package:fan_app_base/extensions/responsive_extensions.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/presentation/providers/match/match_providers.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/providers/connectivity/connectivity_provider.dart';
import 'package:fan_app_base/src/presentation/ui/home/views/calendar_view.dart';
import 'package:fan_app_base/src/presentation/ui/home/views/matches_view.dart';
import 'package:fan_app_base/src/presentation/ui/login/views/login_view.dart';
import 'package:fan_app_base/src/presentation/ui/settings/settings_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/skeleton_box.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:icons_plus/icons_plus.dart';
import '../../../providers/modes/modes_provider.dart';
import '../../profile/views/profile_view.dart';

enum SignedView { matches, profile }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const name = '/';

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends ConsumerState<HomeScreen> {
  // bool _calendarViewEnabled = false;
  bool _didRefreshMatchesAfterOnline = false;
  bool isProfileViewUnseen = false;

  @override
  void initState() {
    super.initState();
    _loadUUID();
  }

  Future<void> _loadUUID() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isProfileViewUnseen = prefs.getBool('isProfileViewUnseen') ?? true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavigationIndexProvider);

    // Escucha conectividad para refrescar partidos cuando vuelva la conexión
    ref.listen<AsyncValue<bool>>(connectivityStatusProvider, (prev, next) {
      if (prev == null) return; // Ignorar la primera vez
      final online = next.value == true;
      final offline = next.value == false;

      if (offline) {
        _didRefreshMatchesAfterOnline = false;
      }
      if (online && !_didRefreshMatchesAfterOnline) {
        _didRefreshMatchesAfterOnline = true;
        ref.invalidate(matchesProvider);
        // if (mounted && currentIndex == 0) {
        //   ScaffoldMessenger.of(context).showSnackBar(
        //     const SnackBar(
        //       content: Text('Conexión establecida. Actualizando partidos.'),
        //     ),
        //   );
        // }
      }
    });

    final responsive = Responsive(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.grey.shade900,
        unselectedItemColor: Colors.grey.shade700,
        backgroundColor: AppTheme.cardsBackground,
        onTap: (index) async {
          ref.read(bottomNavigationIndexProvider.notifier).state = index;
          if (index == 2 && isProfileViewUnseen) {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            prefs.setBool('isProfileViewUnseen', false);
            setState(() {
              isProfileViewUnseen = false;
            });
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(15),
                vertical: context.hp(5),
              ),
              decoration: BoxDecoration(
                color: currentIndex == 0 ? cs.secondary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.calendar_month_outlined),
            ),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(15),
                vertical: context.hp(5),
              ),
              decoration: BoxDecoration(
                color: currentIndex == 1 ? cs.secondary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.sports_soccer_rounded),
            ),
            label: 'Partidos',
          ),

          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(15),
                vertical: context.hp(5),
              ),
              decoration: BoxDecoration(
                color: currentIndex == 2 ? cs.secondary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(FontAwesome.id_card),
            ),
            label: 'Perfil',
          ),
        ],
      ),

      body: IndexedStack(
        index: currentIndex,
        children: [
          _calendarView(responsive),
          _signedView(view: SignedView.matches),
          _signedView(view: SignedView.profile),
        ],
      ),
    );
  }

  Widget _calendarView(Responsive responsive) {
    final matchAsync = ref.watch(matchesProvider);
    return matchAsync.when(
      data: (matches) {
        return CalendarView(matches: matches);
      },
      loading: () => _buildCalendarSkeleton(responsive),
      error: (error, stackTrace) {
        final String errorMessage = error.toString().replaceFirst(
          'Exception: ',
          '',
        );
        return Center(child: Text(errorMessage, textAlign: TextAlign.center));
      },
    );
  }

  Widget _signedView({required SignedView view}) {
    final uuidProvider = ref.watch(userUuidProvider);
    return uuidProvider.when(
      data: (uuid) {
        if (uuid.isEmpty) {
          return LoginView();
        } else {
          final userProvider = ref.watch(userProfileProvider);
          return userProvider.when(
            skipLoadingOnRefresh: false,
            data: (user) {
              SharedService.email = user.email;
              SharedService.photoUrl = user.foto;
              SharedService.uuid = user.id;
              SharedService.nombres = user.nombres;
              SharedService.apellidos = user.apellidos;
              SharedService.userUpdatedAt = user.updatedAt.toString();
              return view == SignedView.matches
                  ? MatchesView(user: user)
                  : ProfileView(user: user);
            },
            loading: () => Center(
              child: GlobalWidgets.circularProgressIndicator(
                radius: 50,
                color: AppTheme.lightModeBlue,
              ),
            ),
            error: (error, _) {
              final String errorMessage = error.toString().replaceFirst(
                'Exception: ',
                '',
              );
              if (errorMessage.contains('Unauthorized')) {
                return LoginView();
              } else if (errorMessage.contains('error en la red') &&
                  uuid.isNotEmpty &&
                  view == SignedView.matches) {
                return MatchesView(
                  offlineView: true,
                  user: User(
                    id: 'id',
                    rol: 'rol',
                    nombres: 'nombres',
                    apellidos: 'apellidos',
                    tipoDocumento: 'tipoDocumento',
                    numDocumento: 'numDocumento',
                    celular: 'celular',
                    email: 'email',
                    tipo: 'tipo',
                    estado: 0,
                    facebookId: 'facebookId',
                    appleId: 'appleId',
                    googleId: 'googleId',
                    datosFacturacion: {},
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );
              } else {
                // Mostrar error pero mantener acceso a configuración (ProfileView)
                if (view == SignedView.profile) {
                  return Scaffold(
                    backgroundColor: AppTheme.lightModeBackground,
                    appBar: AppBar(
                      backgroundColor: AppTheme.lightModeBackground,
                      actions: [
                        IconButton(
                          icon: const Icon(Bootstrap.gear),
                          onPressed: () {
                            // Crear un usuario mínimo para acceder a Settings
                            final minimalUser = User(
                              id: uuid,
                              rol: 'hincha',
                              nombres: SharedService.nombres,
                              apellidos: SharedService.apellidos,
                              tipoDocumento: '',
                              numDocumento: '',
                              celular: SharedService.celular,
                              email: SharedService.email,
                              tipo: 'hincha',
                              estado: 1,
                              facebookId: null,
                              appleId: null,
                              googleId: null,
                              datosFacturacion: {},
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SettingsScreen(user: minimalUser),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    body: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: AppTheme.lightModeErrorRed,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              errorMessage,
                              textAlign: TextAlign.center,
                              style: robotoStyle(400, 16),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              'Puedes acceder a configuración usando el ícono de engranaje arriba',
                              textAlign: TextAlign.center,
                              style: robotoStyle(
                                400,
                                14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return Center(
                  child: Text(errorMessage, textAlign: TextAlign.center),
                );
              }
            },
          );
        }
      },
      loading: () => Center(
        child: GlobalWidgets.circularProgressIndicator(
          radius: 50,
          color: AppTheme.lightModeBlue,
        ),
      ),
      error: (error, stackTrace) => Center(
        child: Text(
          'Error al cargar el usuario. Intenta reiniciar la aplicación.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildCalendarSkeleton(Responsive responsive) {
    final referenceDate = DateTime.now();
    final daysInMonth = DateTime(
      referenceDate.year,
      referenceDate.month + 1,
      0,
    ).day;
    final startWeekday = DateTime(
      referenceDate.year,
      referenceDate.month,
      1,
    ).weekday;

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        centerTitle: false,
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(
                  width: responsive.wPercent(30),
                  height: responsive.hPercent(4),
                  borderRadius: BorderRadius.circular(responsive.hp(25)),
                ),
                Row(
                  children: [
                    SkeletonBox(
                      width: responsive.hPercent(4),
                      height: responsive.hPercent(4),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    SizedBox(width: 8),
                    SkeletonBox(
                      width: responsive.hPercent(4),
                      height: responsive.hPercent(4),
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: 7,
              itemBuilder: (context, index) => Center(
                child: SkeletonBox(
                  width: responsive.hPercent(3),
                  height: responsive.hPercent(2),
                ),
              ),
            ),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: daysInMonth + startWeekday - 1,
              itemBuilder: (context, index) => Center(
                child: SkeletonBox(
                  width: responsive.hPercent(4),
                  height: responsive.hPercent(3.5),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),

            Expanded(
              child: SkeletonBox(
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            SizedBox(height: responsive.hp(2)),
          ],
        ),
      ),
    );
  }
}
