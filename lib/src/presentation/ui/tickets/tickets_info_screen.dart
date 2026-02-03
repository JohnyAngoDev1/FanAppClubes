import 'dart:convert';
import 'package:fan_app_base/src/domain/models/match.dart' as mtc;
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/ui/login/screens/login_screen.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/ticket_locality_manager_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/match_card.dart';
import 'package:fan_app_base/src/presentation/widgets/purchase_resume.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/ticket_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TicketsInfoScreen extends ConsumerStatefulWidget {
  const TicketsInfoScreen({
    super.key,
    required this.match,
    required this.ticketsCount,
  });

  static String name = '/tickets-info';
  final int ticketsCount;
  final mtc.Match match;

  @override
  TicketsInfoScreenState createState() => TicketsInfoScreenState();
}

class TicketsInfoScreenState extends ConsumerState<TicketsInfoScreen> {
  late List<mtc.Ticket> _availableTickets;
  final _formKey = GlobalKey<FormState>();
  late TicketEntry ticketEntry;
  final dateNow = DateTime.now();

  @override
  void initState() {
    _availableTickets = widget.match.tickets
        .where(
          (ticket) =>
              ticket.isLocal &&
              (ticket.soldQuantity < ticket.availableQuantity),
        )
        .toList();
    ticketEntry = TicketEntry(
      match: widget.match,
      user: SharedService.uuid,
      areas: [],
      createdAt: dateNow,
      updatedAt: dateNow,
      billingData: BillingData(
        fullName: "",
        dni: "",
        email: "",
        address: "",
        phone: "",
      ),
    );
    super.initState();
  }

  Future<void> _manageLocalityTickets(mtc.Ticket ticket) async {
    final int ticketsMax = widget.match.company?['maxTicket'] ?? 0;
    int currentTickets = widget.ticketsCount;
    for (final area in ticketEntry.areas) {
      currentTickets += area.attendees.length;
    }

    // Buscar si ya existe un área para este ticket
    final existingAreaIndex = ticketEntry.areas.indexWhere(
      (area) => area.area == ticket.section,
    );
    final existingArea = existingAreaIndex != -1
        ? ticketEntry.areas[existingAreaIndex]
        : null;

    final result = await Navigator.push<Area?>(
      context,
      MaterialPageRoute(
        builder: (context) => TicketLocalityManagerScreen(
          ticket: ticket,
          area: existingArea,
          maxTicketsAllowed: ticketsMax,
          currentTotalTickets:
              currentTickets - (existingArea?.attendees.length ?? 0),
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (existingAreaIndex != -1) {
          if (result.attendees.isEmpty) {
            // Si no hay asistentes, eliminar el área
            ticketEntry.areas.removeAt(existingAreaIndex);
          } else {
            // Actualizar el área existente
            ticketEntry.areas[existingAreaIndex] = result;
          }
        } else {
          // Agregar nueva área solo si tiene asistentes
          if (result.attendees.isNotEmpty) {
            ticketEntry.areas.add(result);
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Comprar entradas'),
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: size.height * 0.18,
                child: MatchCard(match: widget.match, hideDetails: true),
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: size.height * 0.15,
                width: size.width,
                child: Image.asset('assets/images/stadium_default.png'),
              ),
              const SizedBox(height: 10),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    ListView.separated(
                      separatorBuilder: (context, index) => Divider(
                        color: AppTheme.lightModeGreyDivider,
                        height: 25,
                      ),
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(0),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _availableTickets.length,
                      itemBuilder: (context, index) {
                        final ticket = _availableTickets[index];

                        // Calcular cuántas entradas hay en esta localidad
                        // final areaIndex = ticketEntry.areas.indexWhere(
                        //   (area) => area.area == ticket.section,
                        // );
                        // final ticketCount = areaIndex != -1
                        //     ? ticketEntry.areas[areaIndex].attendees.length
                        //     : 0;

                        return InkWell(
                          onTap: () => _manageLocalityTickets(ticket),
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ticket.section,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.lightModeBlack,
                                  ),
                                ),
                              ),
                              Text(
                                '${ticket.price.toStringAsFixed(2)} USD',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.lightModeBlack,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                height: 40,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: AppTheme.lightModeLightBlue,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: SizedBox(
                                  width: 40,
                                  child: IconButton(
                                    onPressed: () =>
                                        _manageLocalityTickets(ticket),
                                    icon:
                                        TicketUtils.getTotalAttendeesInArea(
                                              ticketEntry,
                                              ticket.section,
                                            ) >
                                            0
                                        ? Icon(Icons.edit_outlined)
                                        : Icon(Icons.add),
                                    iconSize: 20,
                                    color: AppTheme.lightModeBlack,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    ticketEntry.areas.isNotEmpty
                        ? PurchaseResume(ticket: ticketEntry)
                        : const SizedBox(),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: size.width,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 13,
                          ),
                          disabledBackgroundColor: cs.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () async {
                          if (ticketEntry.areas.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Debes seleccionar al menos una entrada',
                                  style: robotoStyle(
                                    400,
                                    14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            );
                            return;
                          }
                          if (_formKey.currentState?.validate() != true) {
                            return;
                          }

                          final TicketEntry ticket = TicketEntry(
                            match: widget.match,
                            user: SharedService.uuid,
                            areas: ticketEntry.areas,
                            createdAt: dateNow,
                            updatedAt: dateNow,
                            billingData: ticketEntry.billingData,
                          );

                          await _goToInvoiceDetails(context, ticket);
                        },
                        icon: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: cs.surface,
                        ),
                        label: Text(
                          'Ir a pagar',
                          style: robotoStyle(600, 15, color: cs.surface),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _goToInvoiceDetails(
    BuildContext context,
    TicketEntry ticket,
  ) async {
    final navigatorState = Navigator.of(context);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final prefs = await SharedPreferences.getInstance();
    final uuid = prefs.getString('uuid') ?? '';
    if (uuid.isEmpty) {
      final bool result =
          await navigatorState.push(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          ) ??
          false;
      if (result) {
        if (!context.mounted) return;
        final result = await context.pushNamed(
          "/invoice-data",
          queryParameters: {"ticket": jsonEncode(ticket.toJson())},
        );

        if (result == 'ticket_purchased') {
          _popForPurchasedTicket();
        }
      }
    } else {
      if (!context.mounted) return;
      final result = await context.pushNamed(
        "/invoice-data",
        queryParameters: {"ticket": jsonEncode(ticket.toJson())},
      );

      if (result == 'ticket_purchased') {
        _popForPurchasedTicket();
      }
    }
  }

  void _popForPurchasedTicket() {
    context.pop("ticket_purchased");
  }
}
