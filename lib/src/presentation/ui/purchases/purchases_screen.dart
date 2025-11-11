import 'package:fan_app_base/helpers/date_handler.dart';
import 'package:fan_app_base/src/presentation/providers/tickets/tickets_provider.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/ticket_details_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchasesScreen extends ConsumerStatefulWidget {
  const PurchasesScreen({super.key});

  @override
  ConsumerState<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends ConsumerState<PurchasesScreen> {
  int membershipDiscountPercentage = 0;

  @override
  void initState() {
    SharedPreferences.getInstance().then((prefs) {
      membershipDiscountPercentage = prefs.getInt('descuento_abonado') ?? 0;
      setState(() {});
    });

    super.initState();
  }

  final Map<String, dynamic> _filter = {};

  @override
  Widget build(BuildContext context) {
    final ticketsProvider = ref.watch(ticketFilterProvider(_filter));
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        title: const Text('Compras pasadas'),
        centerTitle: false,
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: ticketsProvider.when(
          data: (tickets) {
            if (tickets == null || tickets.isEmpty) {
              return noTicketsMessage(context);
            }

            _filterTickets(tickets);
            if (tickets.isEmpty) {
              return noTicketsMessage(context);
            }

            return ListView.separated(
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];

                return ListTile(
                  leading: Icon(Icons.shopping_bag_outlined, size: 30),
                  subtitle: Text(
                    "${ticket.match.homeTeam.name} - ${ticket.match.awayTeam.name} - ${fixedDateTimeMin(ticket.updatedAt, separator: " ")} - X${_numOfEntrances(ticket)}",
                    style: robotoTitleSmallStyle(
                      context,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  title: Column(
                    // spacing: 5,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fixedDateTimeDayAndMonth(ticket.updatedAt),
                        style: robotoTitleSmallStyle(context),
                      ),
                      Text(
                        ticket.match.venueTitle,
                        style: robotoTitleMediumStyle(context),
                      ),
                    ],
                  ),

                  // subtitle: Text(
                  //   'Adquiridas: ${fixedDateTime(ticket.createdAt, separator: '/')}',
                  // ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TicketDetailsScreen(
                          ticket: ticket,
                          purchaseView: true,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
          error: (error, _) {
            final strError = error.toString();
            if (strError.contains('No existen registros')) {
              return noTicketsMessage(context);
            }
            return Center(child: Text(strError));
          },
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Center noTicketsMessage(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.cardsBackground,
            ),
            padding: const EdgeInsets.all(20),
            child: Icon(Icons.shopping_bag_outlined, size: 60),
          ),
          const SizedBox(height: 15),
          Text(
            'No has realizado compras todavía',
            style: robotoTitleSmallStyle(context, fontWeight: FontWeight.w500),
          ),
        ],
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

  void _filterTickets(List<TicketEntry> tickets) {
    tickets.removeWhere(
      (ticket) => ticket.areas.any(
        (area) => area.attendees.any((attendee) => attendee.isAbonado),
      ),
    );
  }
}
