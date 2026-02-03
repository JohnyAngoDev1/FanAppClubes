import 'package:fan_app_base/src/domain/models/match.dart' as mtc;
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TicketLocalityManagerScreen extends StatefulWidget {
  const TicketLocalityManagerScreen({
    super.key,
    required this.ticket,
    required this.area,
    required this.maxTicketsAllowed,
    required this.currentTotalTickets,
  });

  static String name = '/ticket-locality-manager';
  final mtc.Ticket ticket;
  final Area? area;
  final int maxTicketsAllowed;
  final int currentTotalTickets;

  @override
  State<TicketLocalityManagerScreen> createState() =>
      _TicketLocalityManagerScreenState();
}

class _TicketLocalityManagerScreenState
    extends State<TicketLocalityManagerScreen> {
  final Map<String, int> _counters = {};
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
    super.initState();
    _counters[attendeeType1] = 0;
    _counters[attendeeType2] = 0;
    _counters[attendeeType3] = 0;
    _counters[attendeeType4] = 0;

    if (widget.area != null) {
      for (final attendee in widget.area!.attendees) {
        _counters[attendee.type] = (_counters[attendee.type] ?? 0) + 1;
      }
    }
  }

  void _incrementCounter(String type) {
    final totalTickets = _counters.values.reduce((a, b) => a + b);
    final totalCurrentTickets = widget.currentTotalTickets + totalTickets;

    if (totalCurrentTickets >= widget.maxTicketsAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.lightModeErrorRed,
          content: Text(
            'No puedes comprar más de ${widget.maxTicketsAllowed} entradas por evento',
            style: robotoStyle(400, 14, color: Colors.white),
          ),
        ),
      );
      return;
    }

    if (totalTickets >= widget.ticket.availableQuantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.lightModeErrorRed,
          content: Text(
            'No hay más entradas disponibles para esta localidad',
            style: robotoStyle(400, 14, color: Colors.white),
          ),
        ),
      );
      return;
    }

    setState(() {
      _counters[type] = (_counters[type] ?? 0) + 1;
    });
  }

  void _decrementCounter(String type) {
    if ((_counters[type] ?? 0) > 0) {
      setState(() {
        _counters[type] = (_counters[type] ?? 0) - 1;
      });
    }
  }

  void _confirmChanges() {
    final List<Attendee> attendees = [];

    _counters.forEach((type, count) {
      for (int i = 0; i < count; i++) {
        final discount = type == attendeeType1 ? 0.0 : 50.0;
        final finalPrice = type == attendeeType1
            ? widget.ticket.price
            : widget.ticket.price * 0.5;

        attendees.add(
          Attendee(
            type: type,
            discount: discount,
            finalPrice: finalPrice,
            ticketCode: "",
            createdAt: dateNow,
            updatedAt: dateNow,
            used: false,
          ),
        );
      }
    });

    final updatedArea = Area(
      price: widget.ticket.price,
      area: widget.ticket.section,
      attendees: attendees,
    );
    context.pop(updatedArea);
  }

  IconData _getAttendeeIcon(String type) {
    if (type == attendeeType1) return Icons.person;
    if (type == attendeeType2) return Icons.child_care;
    if (type == attendeeType3) return Icons.elderly;
    return Icons.accessible;
  }

  double _getPrice(String type) {
    if (type == attendeeType1) return widget.ticket.price;
    return widget.ticket.price * 0.5;
  }

  String _getDiscountText(String type) {
    if (type == attendeeType1) return "";
    return "(-50%) ";
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final totalTickets = _counters.values.reduce((a, b) => a + b);
    final totalPrice =
        (_counters[attendeeType1] ?? 0) * widget.ticket.price +
        (_counters[attendeeType2] ?? 0) * (widget.ticket.price * 0.5) +
        (_counters[attendeeType3] ?? 0) * (widget.ticket.price * 0.5) +
        (_counters[attendeeType4] ?? 0) * (widget.ticket.price * 0.5);

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        centerTitle: false,
        title: Text('Añadir ${widget.ticket.section}'),
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                _buildTicketTypeRow(
                  attendeeType1,
                  _getPrice(attendeeType1),
                  _getDiscountText(attendeeType1),
                ),
                Divider(height: 1, color: AppTheme.lightModeGreyDivider),
                _buildTicketTypeRow(
                  attendeeType2,
                  _getPrice(attendeeType2),
                  _getDiscountText(attendeeType2),
                ),
                Divider(height: 1, color: AppTheme.lightModeGreyDivider),
                _buildTicketTypeRow(
                  attendeeType3,
                  _getPrice(attendeeType3),
                  _getDiscountText(attendeeType3),
                ),
                Divider(height: 1, color: AppTheme.lightModeGreyDivider),
                _buildTicketTypeRow(
                  attendeeType4,
                  _getPrice(attendeeType4),
                  _getDiscountText(attendeeType4),
                ),
              ],
            ),
          ),

          // Footer con total y botón
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: robotoStyle(
                        700,
                        24,
                        color: AppTheme.lightModeBlack,
                      ),
                    ),
                    Text(
                      '\$${totalPrice.toStringAsFixed(2)}',
                      style: robotoStyle(
                        700,
                        24,
                        color: AppTheme.lightModeBlack,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: size.width,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      disabledBackgroundColor: AppTheme.lightModeGrey2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: totalTickets > 0 ? _confirmChanges : null,
                    child: Text(
                      'Guardar',
                      style: robotoStyle(
                        600,
                        16,
                        color: totalTickets > 0
                            ? Colors.white
                            : AppTheme.lightModeGrey,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketTypeRow(String type, double price, String discountText) {
    final count = _counters[type] ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(
            _getAttendeeIcon(type),
            size: 32,
            color: AppTheme.lightModeBlack,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type +
                      (type == attendeeType2
                          ? attendeeType2Complement
                          : type == attendeeType3
                          ? attendeeType3Complement
                          : type == attendeeType4
                          ? attendeeType4Complement
                          : ""),
                  style: robotoLabelLargeStyle(
                    context,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: robotoTitleSmallStyle(
                    context,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightModeBlack,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.lightModeBlack, width: 1),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _decrementCounter(type),
                  icon: const Icon(Icons.remove),
                  style: IconButton.styleFrom(
                    fixedSize: const Size(20, 20),
                    padding: const EdgeInsets.all(0),
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 30),
                  alignment: Alignment.center,
                  child: Text('$count', style: robotoTitleSmallStyle(context)),
                ),
                IconButton(
                  onPressed: () => _incrementCounter(type),
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    fixedSize: const Size(20, 20),
                    padding: const EdgeInsets.all(0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
