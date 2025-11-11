import 'dart:convert';
import 'package:fan_app_base/src/domain/models/match.dart' as mtc;
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/ui/login/screens/login_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/match_card.dart';
import 'package:fan_app_base/src/presentation/widgets/purchase_resume.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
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
  final List<TextEditingController> _controllers = [];
  late TicketEntry ticketEntry;
  Attendee? selectedAttendee;
  final String attendeeType1 = "Adulto";
  final String attendeeType2 = "Niño";
  final String attendeeType3 = "Tercera edad";
  final String attendeeType4 = "Discapacidad";
  final String attendeeType2Complement = " de 3 a 12 años (-50%)";
  final String attendeeType3Complement = " +65 años (-50%)";
  final String attendeeType4Complement = " (-50%)";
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

  Future<void> _showTicketAditionModal(
    Size size,
    int currentValue,
    int index,
    mtc.Ticket ticket,
  ) async {
    setState(() {
      selectedAttendee = null;
    });
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final List<Attendee> attendees = [
          Attendee(
            type: attendeeType1,
            discount: 0,
            finalPrice: ticket.price,
            ticketCode: "",
            createdAt: dateNow,
            updatedAt: dateNow,
            used: false,
          ),
          Attendee(
            type: attendeeType2,
            discount: 50,
            finalPrice: ticket.price * 0.5,
            ticketCode: "",
            createdAt: dateNow,
            updatedAt: dateNow,
            used: false,
          ),
          Attendee(
            type: attendeeType3,
            discount: 50,
            finalPrice: ticket.price * 0.5,
            ticketCode: "",
            createdAt: dateNow,
            updatedAt: dateNow,
            used: false,
          ),
          Attendee(
            type: attendeeType4,
            discount: 50,
            finalPrice: ticket.price * 0.5,
            ticketCode: "",
            createdAt: dateNow,
            updatedAt: dateNow,
            used: false,
          ),
        ];
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: size.height * 0.5,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          ticket.section,
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '\$${selectedAttendee != null ? selectedAttendee!.finalPrice.toStringAsFixed(2) : 0.toStringAsFixed(2)}',
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    ...attendees.map(
                      (attendee) => Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 10),
                            decoration: BoxDecoration(
                              color: selectedAttendee == attendee
                                  ? AppTheme.lightModeTileActiveBlue
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: ListTile(
                              onTap: () => setModalState(() {
                                selectedAttendee = attendee;
                              }),
                              leading: Icon(
                                attendee.type == attendeeType1
                                    ? Icons.person
                                    : attendee.type == attendeeType2
                                    ? Icons.child_care
                                    : attendee.type == attendeeType3
                                    ? Icons.elderly
                                    : Icons.accessible_forward,
                              ),
                              title: Text(
                                _getAttendeeTypeTitle(attendee.type),
                                style: robotoLabelLargeStyle(
                                  context,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              trailing: Text(
                                '\$${attendee.finalPrice.toStringAsFixed(2)}',
                                style: robotoLabelLargeStyle(
                                  context,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          selectedAttendee != null
                              ? selectedAttendee == attendee
                                    ? _getAttendeDiscountDetails(attendee.type)
                                    : const SizedBox()
                              : const SizedBox(),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: size.width,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.lightModeBlue,
                          disabledBackgroundColor: AppTheme.lightModeGrey2,
                        ),
                        onPressed: selectedAttendee != null
                            ? () {
                                final areaIndex = ticketEntry.areas.indexWhere(
                                  (entry) => entry.area == ticket.section,
                                );
                                if (areaIndex != -1) {
                                  // Update existing ticket entry
                                  ticketEntry.areas[areaIndex].attendees.add(
                                    selectedAttendee!,
                                  );
                                } else {
                                  // Create a new ticket entry
                                  final areaEntry = Area(
                                    price: ticket.price,
                                    area: ticket.section,
                                    attendees: [selectedAttendee!],
                                  );
                                  ticketEntry.areas.add(areaEntry);
                                }

                                currentValue++;
                                _controllers[index].text = currentValue
                                    .toString();

                                setState(() {});

                                Navigator.pop(context);
                              }
                            : null,

                        child: Text(
                          "Continuar",
                          style: robotoLabelLargeStyle(
                            context,
                            fontWeight: FontWeight.w600,
                            color: selectedAttendee != null
                                ? AppTheme.lightModeBackground
                                : AppTheme.lightModeGrey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _getAttendeDiscountDetails(String type) {
    return type != attendeeType1
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Icon(Icons.info, color: AppTheme.orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    type == attendeeType4
                        ? "Se podría requerir información adicional para la validación de su entrada"
                        : "Se solicitará su cédula de identidad para ingresar al evento",
                    style: robotoLabelMediumStyle(
                      context,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.orange,
                    ),
                  ),
                ),
              ],
            ),
          )
        : const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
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
                    ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(0),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _availableTickets.length,
                      itemBuilder: (context, index) {
                        final ticket = _availableTickets[index];

                        if (_controllers.length <= index) {
                          _controllers.add(TextEditingController(text: '0'));
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ticket.section,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.lightModeBlack,
                                    ),
                                  ),
                                  // Text(
                                  //   '(Disponibles: ${ticket.availableQuantity})',
                                  //   style: TextStyle(
                                  //     fontSize: 11,
                                  //     fontWeight: FontWeight.w400,
                                  //     color: AppTheme.lightModeBlack.withValues(
                                  //       alpha: 0.5,
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                              Spacer(),
                              Text(
                                '\$${ticket.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.lightModeBlack,
                                ),
                              ),
                              const SizedBox(width: 30),
                              Container(
                                height: 40,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: AppTheme.lightModeBlack,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 40,
                                      child: IconButton(
                                        onPressed: () async {
                                          final currentText =
                                              _controllers[index].text.trim();
                                          int currentValue =
                                              int.tryParse(currentText) ?? 0;

                                          if (currentValue > 0) {
                                            final shouldRemove =
                                                await GlobalWidgets.showConfirmationModal(
                                                  context,
                                                  title:
                                                      "¿Eliminar la entrada?",
                                                  content:
                                                      "¿Estás seguro de que quieres eliminar la última\nentrada de tu lista de compras?",
                                                  confirmText:
                                                      "Eliminar entrada",
                                                  height: size.height * 0.32,
                                                );
                                            if (shouldRemove) {
                                              final areaIndex = ticketEntry
                                                  .areas
                                                  .indexWhere(
                                                    (entry) =>
                                                        entry.area ==
                                                        ticket.section,
                                                  );

                                              ticketEntry
                                                  .areas[areaIndex]
                                                  .attendees
                                                  .removeLast();
                                              currentValue--;
                                              _controllers[index].text =
                                                  currentValue.toString();
                                              if (ticketEntry
                                                  .areas[areaIndex]
                                                  .attendees
                                                  .isEmpty) {
                                                ticketEntry.areas.removeAt(
                                                  areaIndex,
                                                );
                                              }

                                              setState(() {});
                                            }
                                          }
                                        },
                                        icon: const Icon(Icons.remove),
                                        color: AppTheme.lightModeBlack,
                                      ),
                                    ),

                                    SizedBox(
                                      width: 45,
                                      child: Text(
                                        _controllers[index].text.trim(),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 40,
                                      child: IconButton(
                                        onPressed: () async {
                                          final int ticketsMax =
                                              widget
                                                  .match
                                                  .company?['maxTicket'] ??
                                              0;

                                          int currentTickets = 0;

                                          for (final area
                                              in ticketEntry.areas) {
                                            currentTickets +=
                                                area.attendees.length;
                                            currentTickets +=
                                                widget.ticketsCount;
                                          }

                                          if (currentTickets >= ticketsMax) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                backgroundColor:
                                                    AppTheme.lightModeErrorRed,
                                                content: Text(
                                                  'No puedes comprar más de $ticketsMax entradas por evento',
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

                                          final currentText =
                                              _controllers[index].text.trim();
                                          int currentValue =
                                              int.tryParse(currentText) ?? 0;
                                          if (currentValue <
                                              ticket.availableQuantity) {
                                            await _showTicketAditionModal(
                                              size,
                                              currentValue,
                                              index,
                                              ticket,
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.add),
                                        iconSize: 20,
                                        color: AppTheme.lightModeBlack,
                                      ),
                                    ),
                                  ],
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
                          backgroundColor: AppTheme.lightModeBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 13,
                          ),
                          disabledBackgroundColor: AppTheme.lightModeBlue,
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
                          color: AppTheme.lightModeBackground,
                        ),
                        label: Text(
                          'Ir a pagar',
                          style: robotoStyle(
                            600,
                            15,
                            color: AppTheme.lightModeBackground,
                          ),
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

  String _getAttendeeTypeTitle(String type) {
    switch (type) {
      case "Adulto":
        return type;
      case "Niño":
        return type + attendeeType2Complement;
      case "Tercera edad":
        return type + attendeeType3Complement;
      case "Discapacidad":
        return type + attendeeType4Complement;
      default:
        return type;
    }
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
