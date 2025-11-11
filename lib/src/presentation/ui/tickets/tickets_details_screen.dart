import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/ticket_card.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/ticket_utils.dart';
import 'package:flutter/material.dart';
import 'package:no_screenshot/no_screenshot.dart';

class TicketsDetailsScreen extends StatefulWidget {
  const TicketsDetailsScreen({
    super.key,
    required this.tickets,
    this.offline = false,
  });

  final List<TicketEntry> tickets;
  final bool offline;
  static String name = '/tickets-details';

  @override
  State<TicketsDetailsScreen> createState() => _TicketsDetailsScreenState();
}

class _TicketsDetailsScreenState extends State<TicketsDetailsScreen> {
  final _noScreenshot = NoScreenshot.instance;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final allAttendees = TicketUtils.getAllAttendees(widget.tickets);

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        centerTitle: false,
        title: FittedBox(
          child: Text('Entradas (x${_getTicketsCount(widget.tickets)})'),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _noScreenshot.screenshotOn();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (widget.offline)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.wifi_off, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Estás viendo tus tickets en modo offline. Si tienes señal, reinicia para ver cambios recientes.",
                          style: robotoLabelMediumStyle(
                            context,
                            color: Colors.orange.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: size.height * 0.85,
                width: size.width,
                child: allAttendees.length == 1
                    ? Center(
                        child: SizedBox(
                          width: size.width * 0.775,
                          child: TicketCard(
                            ticket: widget.tickets.first,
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
                          final attendeeWithDetails = allAttendees[i];
                          final isAbonado =
                              attendeeWithDetails.attendee.isAbonado;
                          final isChild = attendeeWithDetails.attendee.isChild;
                          final ticketNumber =
                              attendeeWithDetails.attendee.ticketNumber;

                          final ticket = widget.tickets.firstWhere(
                            (t) => t.id == attendeeWithDetails.ticketId,
                          );

                          return SizedBox(
                            width: size.width * 0.775,
                            child: TicketCard(
                              ticket: ticket,
                              attendee: attendeeWithDetails.attendee,
                              area: attendeeWithDetails.area,
                              isAbonado: isAbonado,
                              isChild: isChild,
                              ticketNumber: ticketNumber,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _getTicketsCount(List<TicketEntry> ticket) {
    int count = 0;
    for (final entry in ticket) {
      for (final area in entry.areas) {
        count += area.attendees.length;
      }
    }
    return count;
  }
}
