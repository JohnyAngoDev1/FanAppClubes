import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';

import '../../domain/models/match.dart' as mtch;

class StaticMatchCard extends StatelessWidget {
  const StaticMatchCard({super.key, required this.match});

  final mtch.Match match;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardsBackground,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 1,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: ListTile(
        tileColor: AppTheme.cardsBackground,
        contentPadding: const EdgeInsets.all(0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        minVerticalPadding: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size.width * 0.15,
              child: Column(
                children: [
                  SizedBox(
                    width: size.width * 0.12,
                    height: size.width * 0.12,
                    child: GlobalWidgets.predefinedImage(
                      match.homeTeam.logo,
                      match.homeTeam.name,
                      cacheKey: match.homeTeam.logo,
                      circular: true,
                      "assets/images/custom_team_logo.png",
                    ),
                  ),
                  Text(
                    match.homeTeam.name,
                    textAlign: TextAlign.center,
                    style: robotoStyle(500, 11),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            match.status == "FT"
                ? SizedBox(
                    width: size.width * 0.05,
                    child: Text(
                      "${match.goals.home}",
                      style: robotoStyle(500, 20),
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Column(
                  children: [
                    Text(
                      "${match.venueCity} - ${match.venueName}",
                      style: robotoStyle(400, 10),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      fixedDateTimeMin(match.date, separator: " "),
                      style: robotoStyle(500, 14),
                    ),
                    Text(fixedTimeMin(match.date), style: robotoStyle(300, 10)),
                  ],
                ),
              ),
            ),
            match.status == "FT"
                ? SizedBox(
                    width: size.width * 0.05,
                    child: Text(
                      "${match.goals.away}",
                      style: robotoStyle(500, 20),
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox(),
            SizedBox(
              width: size.width * 0.15,
              child: Column(
                children: [
                  SizedBox(
                    width: size.width * 0.12,
                    height: size.width * 0.12,
                    child: GlobalWidgets.predefinedImage(
                      match.awayTeam.logo,
                      match.awayTeam.name,
                      cacheKey: match.awayTeam.logo,
                      circular: true,
                      "assets/images/custom_team_logo.png",
                    ),
                  ),
                  Text(
                    match.awayTeam.name,
                    textAlign: TextAlign.center,
                    style: robotoStyle(500, 11),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
