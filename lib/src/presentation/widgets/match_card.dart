import 'dart:async';
import 'dart:convert';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/src/data/api/matches/matches_api_service.dart';
import 'package:fan_app_base/src/data/api/tickets/tickets_api_service.dart';
import 'package:fan_app_base/utils/global_navigator.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/providers/tickets/tickets_provider.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/tickets_details_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/responsive.dart';
import 'package:fan_app_base/utils/ticket_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/match.dart' as mtch;

class MatchCard extends ConsumerStatefulWidget {
  const MatchCard({
    super.key,
    required this.match,
    this.hideDetails = false,
    this.hideAcquiredLabel = false,
  });

  final mtch.Match match;
  final bool hideDetails;
  final bool hideAcquiredLabel;

  @override
  MatchCardState createState() => MatchCardState();
}

class MatchCardState extends ConsumerState<MatchCard> {
  final now = DateTime.now();
  Duration countdownDuration = Duration.zero;
  Timer? _timer;
  final _noScreenshot = NoScreenshot.instance;

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when widget is removed
    super.dispose();
  }

  void startCountdownTimer() {
    _timer?.cancel(); // Cancel any existing timer
    DateTime completeMatchDate;

    if (widget.match.hour != null) {
      completeMatchDate = DateTime(
        widget.match.date.year,
        widget.match.date.month,
        widget.match.date.day,
        widget.match.hour!.hour,
        widget.match.hour!.minute,
      );
    } else {
      completeMatchDate = widget.match.date;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final diff = completeMatchDate.difference(now);
      setState(() {
        countdownDuration = diff;
        if (countdownDuration.isNegative) {
          timer.cancel();
          countdownDuration = Duration.zero;
        }
      });
    });
  }

  @override
  void initState() {
    _ticketFilter = {"match": widget.match.id};
    super.initState();
    startCountdownTimer();
  }

  late final Map<String, dynamic> _ticketFilter;
  final Map<String, dynamic> allTicketsFilter = {};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final ticketsProvider = ref.watch(ticketFilterProvider(_ticketFilter));
    final responsive = Responsive(context);

    final bool canBuyTickets =
        TicketUtils.ticketsAvailable(widget.match) &&
        widget.match.status != "FT" &&
        widget.match.isLocal;

    return Container(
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
      padding: const EdgeInsets.all(16),
      child: widget.hideDetails
          ? _matchDetails(size, responsive, ticketsProvider: ticketsProvider)
          : IntrinsicHeight(
              child: Column(
                children: [
                  Expanded(
                    child: _matchDetails(
                      size,
                      responsive,
                      ticketsProvider: ticketsProvider,
                    ),
                  ),
                  widget.match.hour != null
                      ? _matchTimer(size, responsive)
                      : const SizedBox(),
                  SizedBox(height: responsive.hp(10)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _matchPurchasedTickets(ticketsProvider, cs),

                      if (canBuyTickets)
                        SizedBox(
                          width: size.width * 0.4,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cs.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            onPressed: () => _purchaseTickets(widget.match),
                            icon: Icon(Icons.add, color: Colors.white),
                            label: FittedBox(
                              child: Text(
                                "Comprar entradas",
                                style: robotoLabelMediumStyle(
                                  context,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Column _matchDetails(
    final Size size,
    Responsive responsive, {
    AsyncValue<List<TicketEntry>?>? ticketsProvider,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              widget.match.venueTitle,
              textAlign: TextAlign.center,
              style: robotoLabelLargeStyle(
                context,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (!widget.hideAcquiredLabel)
            if (ticketsProvider != null)
              _matchTicketsPurchasedStatus(ticketsProvider),
        ],
      ),
      SizedBox(height: responsive.hp(10)),
      Row(
        children: [
          SizedBox(
            width: responsive.wPercent(18),
            child: Column(
              children: [
                SizedBox(
                  width: responsive.wPercent(10),
                  height: responsive.wPercent(10),
                  child: PredefinedImage(
                    key: ValueKey(widget.match.homeTeam.logo),
                    imgUrl: widget.match.homeTeam.logo,
                    imgId: widget.match.homeTeam.name,
                    circular: true,
                    imgAsset: "assets/images/custom_team_logo.png",
                  ),
                ),
                Text(
                  widget.match.homeTeam.name,
                  textAlign: TextAlign.center,
                  style: robotoLabelSmallStyle(
                    context,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          widget.match.status == "FT"
              ? SizedBox(
                  width: responsive.wPercent(8),
                  height: responsive.wPercent(8),
                  child: Text(
                    "${widget.match.goals.home ?? ""}",
                    style: robotoStyle(500, 20),
                    textAlign: TextAlign.center,
                  ),
                )
              : const SizedBox(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5.0),
              child: Column(
                children: [
                  Text(
                    widget.match.venueName != null
                        ? "${widget.match.venueCity} - ${widget.match.venueName}"
                        : "Lugar por confirmar",
                    style: robotoLabelMediumStyle(context),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    fixedDateTimeMin(widget.match.date, separator: " "),
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    widget.match.hour != null
                        ? fixedTimeMinFromTimeOfDay(widget.match.hour)
                        : "Hora por confirmar",
                    style: robotoLabelMediumStyle(context),
                  ),
                ],
              ),
            ),
          ),
          widget.match.status == "FT"
              ? SizedBox(
                  width: responsive.wPercent(8),
                  height: responsive.wPercent(8),
                  child: Text(
                    "${widget.match.goals.away ?? ""}",
                    style: robotoStyle(500, 20),
                    textAlign: TextAlign.center,
                  ),
                )
              : const SizedBox(),
          SizedBox(
            width: responsive.wPercent(18),
            child: Column(
              children: [
                SizedBox(
                  width: responsive.wPercent(10),
                  height: responsive.wPercent(10),
                  child: PredefinedImage(
                    key: ValueKey(widget.match.awayTeam.logo),
                    imgUrl: widget.match.awayTeam.logo,
                    imgId: widget.match.awayTeam.name,
                    circular: true,
                    imgAsset: "assets/images/custom_team_logo.png",
                  ),
                ),
                Text(
                  widget.match.awayTeam.name,
                  textAlign: TextAlign.center,
                  style: robotoLabelSmallStyle(
                    context,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  Column _matchTimer(final Size size, Responsive responsive) {
    int hoursPassedSinceMatchStarted = -1;

    if (widget.match.status != "FT" && widget.match.hour != null) {
      final matchDate = widget.match.date;
      if (matchDate.year == now.year &&
          matchDate.month == now.month &&
          matchDate.day == now.day) {
        final matchHour = widget.match.hour!.hour;
        if (now.hour >= matchHour) {
          hoursPassedSinceMatchStarted = now.hour - matchHour;
        } else {
          hoursPassedSinceMatchStarted = 0;
        }
      }
    }

    if (widget.match.status == "FT") {
      hoursPassedSinceMatchStarted = 3;
    }

    return Column(
      children: [
        countdownDuration != Duration.zero
            ? Column(
                children: [
                  Text(
                    "Este partido se jugará en",
                    style: robotoLabelMediumStyle(context),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          countdownDuration.inDays < 10
                              ? "0${countdownDuration.inDays}"
                              : "${countdownDuration.inDays}",
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(1)),
                      SizedBox(
                        width: responsive.wPercent(1),
                        child: Text(
                          textAlign: TextAlign.center,
                          ":",
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(1)),
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          countdownDuration.inHours.remainder(24) < 10
                              ? "0${countdownDuration.inHours.remainder(24)}"
                              : "${countdownDuration.inHours.remainder(24)}",
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(1)),
                      SizedBox(
                        width: responsive.wPercent(1),
                        child: Center(
                          child: Text(
                            ":",
                            style: robotoTitleMediumStyle(
                              context,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(1)),
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          countdownDuration.inMinutes.remainder(60) < 10
                              ? "0${countdownDuration.inMinutes.remainder(60)}"
                              : "${countdownDuration.inMinutes.remainder(60)}",
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(1)),
                      SizedBox(
                        width: responsive.wPercent(1),
                        child: Center(
                          child: Text(
                            textAlign: TextAlign.center,
                            ":",
                            style: robotoTitleMediumStyle(
                              context,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(1)),
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          countdownDuration.inSeconds.remainder(60) < 10
                              ? "0${countdownDuration.inSeconds.remainder(60)}"
                              : "${countdownDuration.inSeconds.remainder(60)}",
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          "Días",
                          style: robotoLabelMediumStyle(context),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(3)),
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          "Horas",
                          style: robotoLabelMediumStyle(context),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(3)),
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          "Minutos",
                          style: robotoLabelMediumStyle(context),
                        ),
                      ),
                      SizedBox(width: responsive.wPercent(3)),
                      SizedBox(
                        width: responsive.wPercent(15),
                        child: Text(
                          textAlign: TextAlign.center,
                          "Segundos",
                          style: robotoLabelMediumStyle(context),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : hoursPassedSinceMatchStarted >= 0
            ? Column(
                children: [
                  const SizedBox(height: 10),
                  hoursPassedSinceMatchStarted <= 2
                      ? Text(
                          "Este partido está en progreso",
                          style: robotoLabelMediumStyle(context),
                        )
                      : Text(
                          "Este partido ya pasó",
                          style: robotoLabelMediumStyle(context),
                        ),
                ],
              )
            : const SizedBox(),
      ],
    );
  }

  Widget _matchPurchasedTickets(
    AsyncValue<List<TicketEntry>?> ticketsProvider,
    ColorScheme cs,
  ) {
    return ticketsProvider.when(
      data: (tickets) {
        if (tickets != null && tickets.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.4,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () => _goToTicketDetails(tickets),
                icon: Icon(Icons.local_activity_outlined),
                label: FittedBox(
                  child: Text("Ver entradas", style: robotoStyle(500, 12)),
                ),
              ),
            ),
          );
        }
        return const SizedBox();
      },
      error: (error, _) {
        // final strError = error.toString();
        // if (strError.contains("Unauthorized") ||
        //     strError.contains("Authorization header missing")) {
        //   return GestureDetector(
        //     onTap: () {
        //       ref.read(bottomNavigationIndexProvider.notifier).state = 1;
        //     },
        //     child: Expanded(
        //       child: Text(
        //         "Inicia sesión para ver tickets adquiridos",
        //         style: robotoStyle(
        //           500,
        //           12,
        //           color: Colors.blue.shade600,
        //           decoration: TextDecoration.underline,
        //         ),
        //       ),
        //     ),
        //   );
        // }
        // error = strError.replaceAll("Exception: ", "");
        // return Text("Error: $error");
        return const SizedBox();
      },
      loading: () {
        // return GlobalWidgets.circularProgressIndicator(
        //   color: AppTheme.lightModeBlue,
        // );
        return const SizedBox();
      },
    );
  }

  Widget _matchTicketsPurchasedStatus(
    AsyncValue<List<TicketEntry>?> ticketsProvider,
  ) {
    return ticketsProvider.when(
      data: (tickets) {
        if (tickets != null && tickets.isNotEmpty) {
          return Container(
            decoration: BoxDecoration(
              color: hexOrRGBToColor("#C1EFAF"),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
            child: Row(
              children: [
                Text(
                  String.fromCharCode(Icons.check_rounded.codePoint),
                  style: TextStyle(
                    fontFamily: Icons.check_rounded.fontFamily,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  "Adquirido",
                  style: robotoLabelMediumStyle(
                    context,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox();
      },
      error: (error, _) => const SizedBox(),
      loading: () => const SizedBox(),
    );
  }

  bool _isTokenExpired(String token) {
    // Decode *without* checking signature
    final unverified = JWT.decode(token);
    final exp = unverified.payload['exp'] as int; // seconds since epoch
    final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    return expiry.isBefore(DateTime.now());
  }

  Future<void> _purchaseTickets(mtch.Match matchDetails) async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token') ?? '';

    try {
      SmartDialog.showLoading(
        msg: 'Buscando disponibilidad de tickets...',
        backType: SmartBackType.ignore,
        clickMaskDismiss: false,
      );
      final match = await MatchesApiService.fetchMatchDetails(matchDetails.id);
      SmartDialog.dismiss();
      final parsedMatch = mtch.Match.fromJson(match['data']);
      if (!parsedMatch.availableForPurchase) {
        GlobalNavigator.showBasicAlert(
          "No se pueden comprar tickets",
          "La venta de tickets para este partido ha finalizado.",
          "Ok",
        );
        return;
      }
      if (token.isNotEmpty && !_isTokenExpired(token)) {
        final userUuid = prefs.getString('uuid') ?? '';
        if (userUuid.isEmpty) {
          await _goToTicketsScreen(matchDetails, 0);
        } else {
          final ticketsCount = await _getTicketsCount(matchDetails, userUuid);
          if (_checkTicketsAvailability(matchDetails, ticketsCount)) {
            SmartDialog.dismiss();
            await _goToTicketsScreen(parsedMatch, ticketsCount);
          } else {
            GlobalNavigator.showBasicAlert(
              "No se pueden comprar más tickets",
              "Ha llegado al número máximo de tickets permitidos para compra por usuario.",
              "Ok",
            );
          }
        }
      } else {
        await _goToTicketsScreen(matchDetails, 0);
      }
    } catch (e) {
      GlobalNavigator.showBasicAlert(
        "Error",
        "Ha ocurrido un error inesperado. Inténtalo de nuevo.",
        "Ok",
      );
    } finally {
      SmartDialog.dismiss();
    }
  }

  Future<void> _goToTicketsScreen(
    mtch.Match matchDetails,
    int ticketsCount,
  ) async {
    final result = await context.pushNamed(
      "/tickets-info",
      queryParameters: {
        "match_details": jsonEncode(matchDetails.toJson()),
        "tickets_count": ticketsCount.toString(),
      },
    );

    if (result == 'ticket_purchased') {
      ref.invalidate(ticketFilterProvider);
    }
  }

  Future<int> _getTicketsCount(mtch.Match matchDetails, String userId) async {
    final result = await TicketsApiService.getUserTicketsCount(
      matchDetails.id,
      userId,
    );

    if (result['status'] ?? result['response'] ?? false) {
      return result['oCountTicket'] ?? 999999;
    }

    return 999999; // Default value if no tickets found
  }

  bool _checkTicketsAvailability(mtch.Match matchDetails, int ticketsCount) {
    final companyData = matchDetails.company ?? {};
    final int maxTickets = companyData['maxTicket'] ?? 0;
    if (ticketsCount >= maxTickets) {
      return false; // User has reached the maximum ticket limit
    }
    return true; // Tickets are available for purchase
  }

  void _goToTicketDetails(List<TicketEntry> tickets) async {
    // await Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => AcquiredTicketsScreen(tickets: tickets),
    //   ),
    // );
    final navigatorState = Navigator.of(context);
    // await _noScreenshot.screenshotOff();

    await navigatorState.push(
      MaterialPageRoute(
        builder: (context) => TicketsDetailsScreen(tickets: tickets),
      ),
    );
  }
}
