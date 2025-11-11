import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/src/domain/models/match.dart' as mtc;
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/presentation/providers/connectivity/connectivity_provider.dart';
import 'package:fan_app_base/src/presentation/providers/modes/modes_provider.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/providers/tickets/tickets_provider.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/tickets_details_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/match_card.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MatchesView extends ConsumerStatefulWidget {
  const MatchesView({super.key, required this.user, this.offlineView = false});

  final User user;
  final bool offlineView;

  @override
  MatchesViewState createState() => MatchesViewState();
}

class MatchesViewState extends ConsumerState<MatchesView> {
  final Map<String, dynamic> ticketFilter = {};
  bool _didRefreshAfterOnline = false;
  final _noScreenshot = NoScreenshot.instance;
  User get user => widget.user;

  void refreshTickets() {
    ref.invalidate(ticketFilterProvider(ticketFilter));
    ref.invalidate(userProfileProvider);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final connectivity = ref.watch(connectivityStatusProvider);
    final isOffline = connectivity.maybeWhen(
      data: (v) => !v,
      orElse: () => false,
    );

    // Escuchar conectividad dentro de build (válido en Riverpod para ConsumerState)
    ref.listen<AsyncValue<bool>>(connectivityStatusProvider, (prev, next) {
      final online = next.value == true;
      final offline = next.value == false;
      if (offline) {
        _didRefreshAfterOnline =
            false; // listo para refrescar cuando vuelva la conexión
      }
      if (online && !_didRefreshAfterOnline) {
        _didRefreshAfterOnline = true;
        refreshTickets();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Conexión establecida. Actualizando tus tickets...',
              ),
            ),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      body: SafeArea(
        child: Padding(
          padding: GlobalWidgets.pagePadding(),
          child: Column(
            children: [
              if (isOffline)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.orange),
                    tooltip: 'Reintentar',
                    onPressed: () {
                      refreshTickets();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Intentando recargar tus tickets...'),
                        ),
                      );
                    },
                  ),
                ),
              Expanded(child: _userTickets(size)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> cacheTickets(List<TicketEntry> tickets) async {
    final prefs = await SharedPreferences.getInstance();
    final ticketsJson = tickets.map((t) => t.toJson()).toList();
    await prefs.setString(
      'cached_tickets',
      TicketEntry.encodeList(ticketsJson),
    );
  }

  Future<List<TicketEntry>> getCachedTickets() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('cached_tickets');
    if (cached != null && cached.isNotEmpty) {
      return TicketEntry.decodeList(cached);
    }
    return [];
  }

  Widget _userTickets(Size size) {
    final ticketsProvider = ref.watch(ticketFilterProvider(ticketFilter));
    final referenceNow = DateTime.now();
    final now = DateTime(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
      referenceNow.hour - 2, // Adjusting to avoid timezone issues
      referenceNow.minute,
    );

    return ticketsProvider.when(
      data: (tickets) {
        if (tickets?.isNotEmpty ?? false) {
          // Guardar en caché los tickets obtenidos online
          cacheTickets(tickets!);

          final matches = tickets.map((ticket) => ticket.match).toList();
          List<mtc.Match> upcomingMatches = matches.where((match) {
            DateTime matchDate = match.date;
            if (match.hour != null) {
              matchDate = DateTime(
                matchDate.year,
                matchDate.month,
                matchDate.day,
                match.hour!.hour,
                match.hour!.minute,
              );
            }
            return matchDate.isAfter(now);
          }).toList();

          List<mtc.Match> pastMatches = matches.where((match) {
            DateTime matchDate = match.date;
            if (match.hour != null) {
              matchDate = DateTime(
                matchDate.year,
                matchDate.month,
                matchDate.day,
                match.hour!.hour,
                match.hour!.minute,
              );
            }
            return matchDate.isBefore(now);
          }).toList();

          List<mtc.Match> uniqueUpcomingMatches = [];
          for (var match in upcomingMatches) {
            if (!uniqueUpcomingMatches.any((m) => m.id == match.id)) {
              uniqueUpcomingMatches.add(match);
            }
          }

          List<Map<String, dynamic>> upcomingMatchesTickets = [];
          for (var match in uniqueUpcomingMatches) {
            final ticketsForMatch = tickets
                .where((ticket) => ticket.match.id == match.id)
                .toList();
            upcomingMatchesTickets.add({
              "match": match,
              "tickets": ticketsForMatch,
            });
          }

          List<mtc.Match> uniquePastMatches = [];
          for (var match in pastMatches) {
            if (!uniquePastMatches.any((m) => m.id == match.id)) {
              uniquePastMatches.add(match);
            }
          }
          List<Map<String, dynamic>> pastMatchesTickets = [];
          for (var match in uniquePastMatches) {
            final ticketsForMatch = tickets
                .where((ticket) => ticket.match.id == match.id)
                .toList();
            pastMatchesTickets.add({
              "match": match,
              "tickets": ticketsForMatch,
            });
          }

          return Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Mis próximos partidos",
                  style: robotoTitleSmallStyle(
                    context,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              upcomingMatchesTickets.isEmpty
                  ? _noMatchesContainer(size)
                  : SizedBox(
                      height: size.height * 0.25,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(0),
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 5),
                        scrollDirection: Axis.vertical,
                        itemCount: upcomingMatchesTickets.length,
                        itemBuilder: (context, index) {
                          final upcomingMatch = upcomingMatchesTickets[index];
                          return InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TicketsDetailsScreen(
                                  tickets: upcomingMatch["tickets"],
                                  offline: false,
                                ),
                              ),
                            ),
                            child: SizedBox(
                              height: size.height * 0.15,
                              width: size.width,
                              child: MatchCard(
                                match: upcomingMatch["match"],
                                hideDetails: true,
                                hideAcquiredLabel: true,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Partidos pasados",
                  style: robotoTitleSmallStyle(
                    context,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              pastMatchesTickets.isNotEmpty
                  ? Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView.separated(
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              shrinkWrap: true,
                              padding: const EdgeInsets.all(0),
                              scrollDirection: Axis.vertical,
                              itemCount: pastMatchesTickets.length,
                              itemBuilder: (context, index) {
                                final pastMatch = pastMatchesTickets[index];
                                final match = pastMatch["match"];
                                return ListTile(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          TicketsDetailsScreen(
                                            tickets: pastMatch["tickets"],
                                            offline: false,
                                          ),
                                    ),
                                  ),
                                  leading: Icon(Icons.sports_soccer),
                                  title: Text(
                                    fixedDateTimeDayAndMonth(match.date),
                                    style: robotoStyle(400, 12),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${match.homeTeam.name} - ${match.awayTeam.name}",
                                        style: robotoStyle(400, 15),
                                      ),
                                      Text(
                                        match.venueTitle,
                                        style: robotoStyle(300, 13),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    )
                  : _noMatchesContainer(size, areUpcoming: false),
            ],
          );
        } else {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [_noMatchesContainer(size)],
          );
        }
      },
      loading: () => Center(
        child: GlobalWidgets.circularProgressIndicator(
          radius: 50,
          color: AppTheme.lightModeBlue,
        ),
      ),
      error: (error, _) {
        // remove the "Exception:" text
        final String errorMessage = error.toString().replaceFirst(
          'Exception: ',
          '',
        );
        if (errorMessage.contains('No existen registros')) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [_noMatchesContainer(size)],
          );
        } else if (errorMessage.contains('error en la red')) {
          // Si hay error, intentar mostrar tickets cacheados
          return FutureBuilder<List<TicketEntry>>(
            future: getCachedTickets(),
            builder: (context, snapshot) {
              final cachedTickets = snapshot.data ?? [];
              if (cachedTickets.isNotEmpty) {
                // Reutilizar la lógica de arriba para mostrar los tickets cacheados
                final matches = cachedTickets
                    .map((ticket) => ticket.match)
                    .toList();
                List<mtc.Match> upcomingMatches = matches.where((match) {
                  DateTime matchDate = match.date;
                  if (match.hour != null) {
                    matchDate = DateTime(
                      matchDate.year,
                      matchDate.month,
                      matchDate.day,
                      match.hour!.hour,
                      match.hour!.minute,
                    );
                  }
                  return matchDate.isAfter(now);
                }).toList();

                List<mtc.Match> pastMatches = matches.where((match) {
                  DateTime matchDate = match.date;
                  if (match.hour != null) {
                    matchDate = DateTime(
                      matchDate.year,
                      matchDate.month,
                      matchDate.day,
                      match.hour!.hour,
                      match.hour!.minute,
                    );
                  }
                  return matchDate.isBefore(now);
                }).toList();

                List<mtc.Match> uniqueUpcomingMatches = [];
                for (var match in upcomingMatches) {
                  if (!uniqueUpcomingMatches.any((m) => m.id == match.id)) {
                    uniqueUpcomingMatches.add(match);
                  }
                }

                List<Map<String, dynamic>> upcomingMatchesTickets = [];
                for (var match in uniqueUpcomingMatches) {
                  final ticketsForMatch = cachedTickets
                      .where((ticket) => ticket.match.id == match.id)
                      .toList();
                  upcomingMatchesTickets.add({
                    "match": match,
                    "tickets": ticketsForMatch,
                  });
                }

                List<mtc.Match> uniquePastMatches = [];
                for (var match in pastMatches) {
                  if (!uniquePastMatches.any((m) => m.id == match.id)) {
                    uniquePastMatches.add(match);
                  }
                }
                List<Map<String, dynamic>> pastMatchesTickets = [];
                for (var match in uniquePastMatches) {
                  final ticketsForMatch = cachedTickets
                      .where((ticket) => ticket.match.id == match.id)
                      .toList();
                  pastMatchesTickets.add({
                    "match": match,
                    "tickets": ticketsForMatch,
                  });
                }

                return Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Mis próximos partidos (offline)",
                        style: robotoTitleSmallStyle(
                          context,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    upcomingMatchesTickets.isEmpty
                        ? _noMatchesContainer(size)
                        : SizedBox(
                            height: size.height * 0.25,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(0),
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 5),
                              scrollDirection: Axis.vertical,
                              itemCount: upcomingMatchesTickets.length,
                              itemBuilder: (context, index) {
                                final upcomingMatch =
                                    upcomingMatchesTickets[index];
                                return InkWell(
                                  onTap: () async {
                                    final navigatorState = Navigator.of(
                                      context,
                                    );
                                    // await _noScreenshot.screenshotOff();
                                    navigatorState.push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            TicketsDetailsScreen(
                                              tickets: upcomingMatch["tickets"],
                                              offline: true,
                                            ),
                                      ),
                                    );
                                  },
                                  child: SizedBox(
                                    height: size.height * 0.15,
                                    width: size.width,
                                    child: MatchCard(
                                      match: upcomingMatch["match"],
                                      hideDetails: true,
                                      hideAcquiredLabel: true,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Partidos pasados (offline)",
                        style: robotoTitleSmallStyle(
                          context,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    pastMatchesTickets.isNotEmpty
                        ? Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: ListView.separated(
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(height: 8),
                                    shrinkWrap: true,
                                    padding: const EdgeInsets.all(0),
                                    scrollDirection: Axis.vertical,
                                    itemCount: pastMatchesTickets.length,
                                    itemBuilder: (context, index) {
                                      final pastMatch =
                                          pastMatchesTickets[index];
                                      final match = pastMatch["match"];
                                      return ListTile(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TicketsDetailsScreen(
                                                  tickets: pastMatch["tickets"],
                                                  offline: true,
                                                ),
                                          ),
                                        ),
                                        leading: Icon(Icons.sports_soccer),
                                        title: Text(
                                          fixedDateTimeDayAndMonth(match.date),
                                          style: robotoStyle(400, 12),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${match.homeTeam.name} - ${match.awayTeam.name}",
                                              style: robotoStyle(400, 15),
                                            ),
                                            Text(
                                              match.venueTitle,
                                              style: robotoStyle(300, 13),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        : _noMatchesContainer(size, areUpcoming: false),
                  ],
                );
              } else {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [_noMatchesContainer(size)],
                );
              }
            },
          );
        } else {
          return Center(child: Text(errorMessage));
        }
      },
    );
  }

  Container _noMatchesContainer(Size size, {bool areUpcoming = true}) {
    return Container(
      // margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardsBackground,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 1,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      width: size.width,
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          SizedBox(height: size.height * 0.02),
          Icon(
            Icons.sports_soccer,
            color: AppTheme.lightModeBlack,
            size: size.height * 0.035,
          ),
          SizedBox(height: size.height * 0.01),
          Text(
            areUpcoming
                ? "No tienes partidos próximamente"
                : "No tienes compras en partidos pasados",
            style: robotoStyle(
              500,
              size.height * 0.018,
              color: AppTheme.lightModeBlack,
            ),
          ),
          SizedBox(height: size.height * 0.02),
          areUpcoming
              ? Column(
                  children: [
                    SizedBox(
                      child: ElevatedButton.icon(
                        style: ButtonStyle(
                          shadowColor: WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                          surfaceTintColor: WidgetStatePropertyAll(
                            AppTheme.lightModeLightBlue,
                          ),
                          backgroundColor: WidgetStatePropertyAll(
                            AppTheme.lightModeLightBlue,
                          ),
                        ),
                        label: Text(
                          "Ir a los partidos",
                          style: robotoStyle(
                            500,
                            size.height * 0.015,
                            color: AppTheme.lightModeBlack,
                          ),
                        ),
                        onPressed: () =>
                            ref
                                    .read(
                                      bottomNavigationIndexProvider.notifier,
                                    )
                                    .state =
                                0,
                        icon: Icon(
                          Icons.arrow_forward,
                          color: AppTheme.lightModeBlack,
                          size: size.height * 0.02,
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                  ],
                )
              : const SizedBox(),
        ],
      ),
    );
  }
}
