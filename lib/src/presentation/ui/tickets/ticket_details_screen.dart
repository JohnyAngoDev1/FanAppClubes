import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/purchase_resume.dart';
import 'package:fan_app_base/src/presentation/widgets/ticket_card.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/utils/ticket_utils.dart';
import 'package:flutter/material.dart';

class TicketDetailsScreen extends StatelessWidget {
  const TicketDetailsScreen({
    super.key,
    required this.ticket,
    this.purchaseView = false,
    this.offlineView = false,
  });

  final TicketEntry ticket;
  final bool purchaseView;
  final bool offlineView;
  static String name = '/ticket-details';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final allAttendees = TicketUtils.getAllAttendees([ticket]);

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        centerTitle: false,
        title: FittedBox(
          child: Text(
            purchaseView
                ? 'Detalle de la compra'
                : 'Entradas (x${_getTicketsCount(ticket)})',
          ),
        ),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: size.height * 0.85,
                width: size.width,
                child: allAttendees.length == 1
                    ? Center(
                        child: SizedBox(
                          width: size.width * 0.775,
                          child: TicketCard(
                            ticket: ticket,
                            attendee: allAttendees.single.attendee,
                            area: allAttendees.single.area,
                            isAbonado: allAttendees.single.attendee.isAbonado,
                            isChild: allAttendees.single.attendee.isChild,
                            ticketNumber:
                                allAttendees.single.attendee.ticketNumber,
                          ),
                        ),
                      )
                    : ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 20),
                        itemCount: allAttendees.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, i) {
                          final attendeeWithArea = allAttendees[i];
                          final isAbonado = attendeeWithArea.attendee.isAbonado;
                          final isChild = attendeeWithArea.attendee.isChild;
                          final ticketNumber =
                              attendeeWithArea.attendee.ticketNumber;

                          return SizedBox(
                            width: size.width * 0.775,
                            child: TicketCard(
                              ticket: ticket,
                              attendee: attendeeWithArea.attendee,
                              area: attendeeWithArea.area,
                              isAbonado: isAbonado,
                              isChild: isChild,
                              ticketNumber: ticketNumber,
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),
              PurchaseResume(ticket: ticket),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  int _getTicketsCount(TicketEntry ticket) {
    int count = 0;
    for (final area in ticket.areas) {
      count += area.attendees.length;
    }
    return count;
  }
}
