import 'package:fan_app_base/src/presentation/widgets/match_card.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fan_app_base/src/domain/models/match.dart' as mtch;

class SeasonView extends ConsumerStatefulWidget {
  const SeasonView({super.key, required this.matches});

  final List<mtch.Match> matches;

  @override
  SeasonViewState createState() => SeasonViewState();
}

class SeasonViewState extends ConsumerState<SeasonView> {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemCount: widget.matches.length,
      itemBuilder: (context, index) {
        final mtch.Match match = widget.matches[index];

        final previousMatchMonth = index > 0
            ? widget.matches[index - 1].date.month
            : match.date.month;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (previousMatchMonth != match.date.month || index == 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  fixedDateTimeMonth(match.date),
                  style: robotoStyle(500, 14),
                ),
              ),
            MatchCard(match: match),
          ],
        );
      },
    );
  }
}
