import 'package:fan_app_base/src/domain/models/match.dart' as mtch;
import 'package:fan_app_base/src/presentation/providers/company/company_provider.dart';
import 'package:fan_app_base/src/presentation/providers/configs/configs_provider.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/subscriptions_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/match_card.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/utils/responsive.dart';
import 'package:fan_app_base/utils/url_launcher_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:icons_plus/icons_plus.dart';

class CalendarView extends ConsumerStatefulWidget {
  const CalendarView({super.key, required this.matches});

  final List<mtch.Match> matches;

  @override
  CalendarViewState createState() => CalendarViewState();
}

class CalendarViewState extends ConsumerState<CalendarView> {
  late DateTime referenceDate;
  mtch.Match? foundMatch;
  late int daysInMonth;
  late int startWeekday;
  String? supportNumber;
  DateTime now = DateTime.now();

  @override
  void initState() {
    final firstMatch = widget.matches.isNotEmpty ? widget.matches.first : null;
    if (firstMatch != null) {
      final companyData = firstMatch.company;
      if (companyData != null) {
        supportNumber = companyData['telefono'];
      }
    }
    _selectDate(DateTime(now.year, now.month, now.day));
    super.initState();
  }

  void _showMonthYearPicker(Responsive responsive) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final years = List.generate(11, (index) => 2025 + index);

        int selectedYear = referenceDate.year;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: responsive.hPercent(60),
              // height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                children: [
                  SizedBox(height: responsive.hp(16)),
                  Text(
                    "Selecciona mes y año",
                    style: robotoStyle(
                      600,
                      responsive.sp(18),
                      color: AppTheme.lightModeBlack,
                    ),
                  ),
                  SizedBox(height: responsive.hp(16)),
                  SizedBox(
                    height: responsive.hPercent(6),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: years.length,
                      itemBuilder: (context, index) {
                        final year = years[index];
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.wp(8),
                          ),
                          child: ChoiceChip(
                            label: Text(
                              "$year",
                              style: robotoStyle(
                                500,
                                responsive.sp(16),
                                color: selectedYear == year
                                    ? AppTheme.lightModeBackground
                                    : AppTheme.lightModeBlack,
                              ),
                            ),
                            selectedShadowColor: AppTheme.cardsBackground,
                            selectedColor: AppTheme.lightModeBlue,

                            checkmarkColor: AppTheme.lightModeBackground,
                            selected: selectedYear == year,
                            onSelected: (_) {
                              setModalState(() {
                                selectedYear = year;
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        final monthDate = DateTime(0, index + 1);
                        final monthName = monthInText(monthDate.month, "es");
                        return ListTile(
                          title: Text(
                            monthName,
                            style: robotoStyle(
                              500,
                              responsive.sp(16),
                              color: AppTheme.lightModeBlack,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            setState(() {
                              foundMatch = null;
                              referenceDate = DateTime(
                                selectedYear,
                                index + 1,
                                1,
                              );
                              daysInMonth = DateTime(
                                referenceDate.year,
                                referenceDate.month + 1,
                                0,
                              ).day;
                              startWeekday = DateTime(
                                referenceDate.year,
                                referenceDate.month,
                                1,
                              ).weekday;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _selectDate(DateTime date) {
    referenceDate = date;
    daysInMonth = DateTime(referenceDate.year, referenceDate.month + 1, 0).day;
    startWeekday = DateTime(referenceDate.year, referenceDate.month, 1).weekday;
    foundMatch = null;
    for (var match in widget.matches) {
      final matchDate = match.date;
      if (DateTime(matchDate.year, matchDate.month, matchDate.day) == date) {
        foundMatch = match;

        break;
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final responsive = Responsive(context);
    final subscriberTitle = ref.watch(subscriberTitleProvider);
    final subscriberDescription = ref.watch(subscriberDescriptionProvider);
    final userUuidAsync = ref.watch(userUuidProvider);
    final cs = Theme.of(context).colorScheme;
    final companySubscriptionsEnabled = ref.watch(
      companySubscriptionsEnabledProvider,
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () =>
                  UrlLauncherUtils.launchWhatsAppUri(context, supportNumber),
              child: Row(
                children: [
                  Icon(Icons.support, color: AppTheme.lightModeBlueEmphasis),
                  const SizedBox(width: 5),
                  Text(
                    'Ayuda',
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightModeBlueEmphasis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: PredefinedImage(
                imgUrl: ref.read(companyLogoUrlProvider) ?? '',
                imgId: ref.read(companyIdProvider) ?? '',
                imgAsset: 'assets/images/custom_team_logo.png',
              ),
            ),
            const SizedBox(width: 8),
            Text(
              ref.read(companyNameProvider) ?? 'minName',
              style: robotoTitleMediumStyle(
                context,
                color: AppTheme.lightModeBlack,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mostrar el contenedor de suscripción solo si hay sesión activa
            userUuidAsync.when(
              data: (uuid) {
                if (uuid.isEmpty || !companySubscriptionsEnabled) {
                  return const SizedBox.shrink();
                }
                return Container(
                  height: 100,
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subscriberTitle ?? "¿Aún no eres abonado?",
                              style: robotoLabelMediumStyle(
                                context,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.lightModePrimaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              maxLines: 1,
                              subscriberDescription ??
                                  "Compra tu abono y apoya a tu equipo",
                              textAlign: TextAlign.justify,
                              style: robotoLabelLargeStyle(
                                context,

                                color: AppTheme.lightModeGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () async {
                                final userProvider = ref.read(
                                  userProfileProvider,
                                );
                                await userProvider.when(
                                  data: (user) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            SubscriptionsScreen(userData: user),
                                      ),
                                    );
                                  },
                                  loading: () {},
                                  error: (error, stackTrace) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Error al cargar usuario: $error',
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Text(
                                "Comprar abono",
                                style: robotoLabelLargeStyle(
                                  context,
                                  color: AppTheme.lightModeBlueEmphasis,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Icon(
                          FontAwesome.id_card,
                          color: AppTheme.lightModeBlack,
                          size: 50,
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox(),
              error: (_, _) => const SizedBox(),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => _showMonthYearPicker(responsive),
                  child: Row(
                    children: [
                      Text(
                        fixedDateTimeMonth(referenceDate),
                        style: robotoStyle(
                          600,
                          responsive.sp(17),
                          color: AppTheme.lightModeBlack,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.arrow_drop_down,
                        color: AppTheme.lightModeBlack,
                        size: size.height * 0.02,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        CupertinoIcons.back,
                        color: AppTheme.lightModeBlack,
                        size: size.height * 0.02,
                      ),
                      onPressed: () {
                        setState(() {
                          foundMatch = null;

                          referenceDate = DateTime(
                            referenceDate.year,
                            referenceDate.month - 1,
                          );
                          if (referenceDate.year == now.year &&
                              referenceDate.month == now.month) {
                            referenceDate = DateTime(
                              now.year,
                              now.month,
                              now.day,
                            );
                          }
                          daysInMonth = DateTime(
                            referenceDate.year,
                            referenceDate.month + 1,
                            0,
                          ).day;
                          startWeekday = DateTime(
                            referenceDate.year,
                            referenceDate.month,
                            1,
                          ).weekday;
                        });
                      },
                    ),

                    IconButton(
                      icon: Icon(
                        CupertinoIcons.forward,
                        color: AppTheme.lightModeBlack,
                        size: size.height * 0.02,
                      ),
                      onPressed: () {
                        setState(() {
                          foundMatch = null;
                          referenceDate = DateTime(
                            referenceDate.year,
                            referenceDate.month + 1,
                          );
                          final now = DateTime.now();
                          if (referenceDate.year == now.year &&
                              referenceDate.month == now.month) {
                            referenceDate = DateTime(
                              now.year,
                              now.month,
                              now.day,
                            );
                          }

                          daysInMonth = DateTime(
                            referenceDate.year,
                            referenceDate.month + 1,
                            0,
                          ).day;
                          startWeekday = DateTime(
                            referenceDate.year,
                            referenceDate.month,
                            1,
                          ).weekday;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio:
                    responsive.wp(50.86) / responsive.hp(45), // = ~ 1.06
              ),
              itemCount: 7,
              itemBuilder: (BuildContext context, int index) {
                return Center(
                  child: Text(
                    ["L", "M", "M", "J", "V", "S", "D"][index],
                    style: robotoStyle(
                      600,
                      responsive.sp(16),
                      color: AppTheme.lightModeGrey,
                    ),
                  ),
                );
              },
            ),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio:
                    responsive.wp(53) / responsive.hp(45), // = ~ 1.06
              ),
              itemCount: daysInMonth + startWeekday - 1,
              itemBuilder: (BuildContext context, int index) {
                if (index < startWeekday - 1) {
                  return Container();
                } else {
                  final int day = index - startWeekday + 2;
                  final int month = referenceDate.month;
                  final int year = referenceDate.year;

                  final DateTime date = DateTime(year, month, day);
                  bool isSelected = false;

                  isSelected =
                      referenceDate.year == year &&
                      referenceDate.month == month &&
                      referenceDate.day == day;

                  bool hasFixture = false;
                  bool isToday = false;
                  if (date.year == now.year &&
                      date.month == now.month &&
                      date.day == now.day) {
                    isToday = true;
                  }
                  String fixtureTeamLogo = "";
                  String fixtureTeamName = "";
                  bool isLocal = false;

                  for (var match in widget.matches) {
                    final matchDate = match.date;
                    final fixtureDay = matchDate.day;
                    final fixtureMonth = matchDate.month;
                    final fixtureYear = matchDate.year;
                    final fixtureDateMin = DateTime(
                      fixtureYear,
                      fixtureMonth,
                      fixtureDay,
                    );
                    final dateTime = DateTime(year, month, day);
                    if (fixtureDateMin == dateTime) {
                      isLocal = match.isLocal;
                      hasFixture = true;
                      fixtureTeamLogo = isLocal
                          ? match.awayTeam.logo
                          : match.homeTeam.logo;
                      fixtureTeamName = isLocal
                          ? match.awayTeam.name
                          : match.homeTeam.name;
                    }
                  }

                  return GestureDetector(
                    onTap: () => _selectDate(date),
                    child: Center(
                      child: Container(
                        width: size.height * 0.05,
                        height: size.height * 0.05,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: _cardBorder(isSelected, hasFixture, isToday),
                          color: _cardColor(isSelected, hasFixture),
                        ),
                        child: hasFixture
                            ? SizedBox(
                                width: size.height * 0.03,
                                height: size.height * 0.03,
                                child: GlobalWidgets.predefinedImage(
                                  fixtureTeamLogo,
                                  fixtureTeamName,
                                  cacheKey: fixtureTeamLogo,
                                  circular: true,
                                  "assets/images/custom_team_logo.png",
                                ),
                              )
                            : Center(
                                child: Text(
                                  "$day",
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: responsive.sp(16),
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.none,
                                    color: !isToday
                                        ? AppTheme.lightModeBlack
                                        : AppTheme.lightModeBlue,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Column(
                children: [
                  foundMatch != null
                      ? MatchCard(
                          key: ValueKey(foundMatch!.id),
                          match: foundMatch!,
                        )
                      : Container(
                          width: double.infinity,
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
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.sports_soccer,
                                  color: AppTheme.lightModeBlack,
                                  size: size.height * 0.035,
                                ),
                                SizedBox(height: size.height * 0.01),
                                Text(
                                  "No hay evento para esta fecha",
                                  style: robotoStyle(
                                    500,
                                    size.height * 0.018,
                                    color: AppTheme.lightModeBlack,
                                  ),
                                ),
                                SizedBox(height: size.height * 0.02),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ButtonStyle(
                                      shadowColor: WidgetStatePropertyAll(
                                        Colors.transparent,
                                      ),
                                      surfaceTintColor: WidgetStatePropertyAll(
                                        cs.secondary,
                                      ),
                                      backgroundColor: WidgetStatePropertyAll(
                                        cs.secondary,
                                      ),
                                    ),
                                    label: Text(
                                      "Ir al siguiente evento",
                                      style: robotoStyle(
                                        500,
                                        size.height * 0.015,
                                        color: AppTheme.lightModeBlack,
                                      ),
                                    ),
                                    onPressed: () {
                                      final nextMatch = widget.matches.reversed
                                          .firstWhere(
                                            (match) => match.date.isAfter(
                                              referenceDate,
                                            ),
                                            orElse: () => widget.matches.first,
                                          );
                                      final nextMatchDate = nextMatch.date;
                                      _selectDate(
                                        DateTime(
                                          nextMatchDate.year,
                                          nextMatchDate.month,
                                          nextMatchDate.day,
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.arrow_forward,
                                      color: AppTheme.lightModeBlack,
                                      size: size.height * 0.02,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),
            SizedBox(height: responsive.hp(10)),
          ],
        ),
      ),
    );
  }

  Color _cardColor(bool isSelected, bool hasFixture) {
    if (isSelected) {
      return Colors.transparent;
    } else if (hasFixture) {
      return AppTheme.cardsBackground;
    } else {
      return Colors.transparent;
    }
  }

  Border? _cardBorder(bool isSelected, bool hasFixture, bool isToday) {
    if (isToday) {
      return Border.all(color: AppTheme.lightModeBlue, width: 1);
    } else if (isSelected) {
      return Border.all(color: AppTheme.calendarSelectionDayColor, width: 1);
    } else if (hasFixture) {
      return null;
    } else {
      return null;
    }
  }
}
