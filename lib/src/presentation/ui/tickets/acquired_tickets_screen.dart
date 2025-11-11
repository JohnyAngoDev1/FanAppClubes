import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/ticket_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AcquiredTicketsScreen extends StatefulWidget {
  final List<TicketEntry> tickets;

  const AcquiredTicketsScreen({super.key, required this.tickets});

  @override
  State<AcquiredTicketsScreen> createState() => _AcquiredTicketsScreenState();
}

class _AcquiredTicketsScreenState extends State<AcquiredTicketsScreen> {
  int membershipDiscountPercentage = 0;

  @override
  void initState() {
    SharedPreferences.getInstance().then((prefs) {
      membershipDiscountPercentage = prefs.getInt('descuento_abonado') ?? 0;
      setState(() {});
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        title: const Text('Mis tickets'),
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: ListView.separated(
          separatorBuilder: (context, index) => const SizedBox(height: 15),
          itemCount: widget.tickets.length,
          itemBuilder: (context, index) {
            final ticket = widget.tickets[index];
            return Container(
              decoration: BoxDecoration(
                color: AppTheme.cardsBackground,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppTheme.cardsBackground, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightModeBlack.withValues(alpha: 0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ListTile(
                title: Text(
                  textAlign: TextAlign.center,
                  "${ticket.match.homeTeam.name} vs ${ticket.match.awayTeam.name}",
                  style: robotoStyle(500, 16),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    spacing: 5,
                    children: [
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.person_2_fill,
                            color: AppTheme.lightModeBlue,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "${_numOfEntrances(ticket)}",
                            style: robotoStyle(400, 15),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.money_dollar_circle_fill,
                            color: AppTheme.lightModeBlue,
                          ),
                          SizedBox(width: 10),

                          Text(
                            MoneyUtils.formatCurrency(_getSubtotal(ticket)),
                            style: robotoStyle(400, 15),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.calendar,
                            color: AppTheme.lightModeBlue,
                          ),
                          SizedBox(width: 10),
                          Text(
                            fixedDateTime(ticket.updatedAt, separator: '/'),
                            style: robotoStyle(400, 15),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // subtitle: Text(
                //   'Adquiridas: ${fixedDateTime(ticket.createdAt, separator: '/')}',
                // ),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TicketDetailsScreen(ticket: ticket),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  int _numOfEntrances(TicketEntry ticket) {
    int counter = 0;
    for (final area in ticket.areas) {
      counter += area.attendees.length;
    }
    return counter;
  }

  double _getSubtotal(TicketEntry ticket) {
    double subtotal = 0;
    for (final ticket in ticket.areas) {
      for (final attendee in ticket.attendees) {
        subtotal += attendee.finalPrice;
      }
    }

    if (ticket.discountCode != null) {
      subtotal -= ticket.discountCode!.descuento;
    }

    subtotal -= _getMembershipDiscount(ticket);
    return subtotal;
  }

  double _getMembershipDiscount(TicketEntry ticket) {
    double discount = 0;
    for (final area in ticket.areas) {
      for (final attendee in area.attendees) {
        if (attendee.aplicaDescuentoPorMembresia) {
          discount +=
              attendee.finalPrice * (membershipDiscountPercentage / 100);
        }
      }
    }
    return discount;
  }
}
