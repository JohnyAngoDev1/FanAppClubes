import 'package:fan_app_base/extensions/double_extensions.dart';
import 'package:fan_app_base/src/domain/models/match.dart' as mtc;
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../src/domain/models/match.dart' as mtch;

class AttendeeWithDetails {
  final Attendee attendee;
  final Area area;
  final mtc.Match match;
  final String ticketId;

  AttendeeWithDetails(this.attendee, this.area, this.match, this.ticketId);
}

class TicketUtils {
  static List<AttendeeWithDetails> getAllAttendees(List<TicketEntry> ticket) {
    final List<AttendeeWithDetails> all = [];

    for (final entry in ticket) {
      for (final area in entry.areas) {
        for (final attendee in area.attendees) {
          all.add(AttendeeWithDetails(attendee, area, entry.match, entry.id));
        }
      }
    }
    return all;
  }

  static bool ticketsAvailable(mtch.Match match) {
    bool foundTickets = false;
    for (var ticket in match.tickets) {
      if (ticket.availableQuantity > 0) {
        foundTickets = true;
        break;
      }
    }
    return match.tickets.isNotEmpty && foundTickets;
  }

  static double calculateTotalPrice(TicketEntry ticket) {
    double subtotal = 0;
    for (final ticket in ticket.areas) {
      for (final attendee in ticket.attendees) {
        subtotal += attendee.finalPrice;
      }
    }
    subtotal -= ticket.discountCode != null
        ? (ticket.discountCode!.descuento * subtotal) / 100
        : 0;
    return subtotal * 1.15;
  }

  static double calculateTotalTicketsPrice(TicketEntry ticket) {
    double totalTickets = 0;
    for (final ticket in ticket.areas) {
      for (final attendee in ticket.attendees) {
        totalTickets += attendee.finalPrice;
      }
    }
    return totalTickets;
  }

  static int calculateTotalTickets(TicketEntry ticket) {
    int totalTickets = 0;
    for (final area in ticket.areas) {
      totalTickets += area.attendees.length;
    }
    return totalTickets;
  }

  static Future<double> calculateTotalDiscounts(TicketEntry ticket) async {
    return await getMembershipDiscount(ticket) + getCodeAppliedDiscount(ticket);
  }

  static Future<double> getMembershipDiscount(TicketEntry ticket) async {
    final prefs = await SharedPreferences.getInstance();
    final membershipDiscountPercentage = prefs.getInt('descuento_abonado') ?? 0;
    double discount = 0;
    for (final area in ticket.areas) {
      for (final attendee in area.attendees) {
        if (attendee.aplicaDescuentoPorMembresia) {
          discount +=
              (attendee.finalPrice * (membershipDiscountPercentage / 100))
                  .toMoney();
        }
      }
    }
    return discount;
  }

  static double getCodeAppliedDiscount(TicketEntry ticket) {
    if (ticket.discountCode != null) {
      return ticket.discountCode!.descuento;
    }
    return 0.0;
  }

  static Future<TicketEntry> completeWithCalculatedValues(
    TicketEntry ticket,
  ) async {
    final totalTickets = calculateTotalTicketsPrice(ticket);
    final finalDescuento = await calculateTotalDiscounts(ticket);
    final subtotal = totalTickets - finalDescuento;
    final iva = (subtotal * 0.15).toMoney();
    final impuestoMunicipal = (subtotal * 0.05).toMoney();
    final total = subtotal + iva + impuestoMunicipal;

    return TicketEntry(
      id: ticket.id,
      match: ticket.match,
      user: ticket.user,
      areas: ticket.areas,
      status: ticket.status,
      total: total,
      subtotal: subtotal,
      finalDescuento: finalDescuento,
      iva: iva,
      impuestoMunicipal: impuestoMunicipal,
      discountCode: ticket.discountCode,
      logic: ticket.logic,
      billingData: ticket.billingData,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
    );
  }

  /// Obtiene el número total de asistentes en un área específica
  static int getTotalAttendeesInArea(TicketEntry ticket, String areaName) {
    final area = ticket.areas.firstWhere(
      (area) => area.area == areaName,
      orElse: () => Area(area: areaName, price: 0.0, attendees: []),
    );
    return area.attendees.length;
  }

  static double calculateAttendeeFinalPrice(
    Attendee attendee,
    TicketEntry ticket,
  ) {
    int subscriberDiscount = 0;
    if (attendee.aplicaDescuentoPorMembresia) {
      subscriberDiscount = ticket.abonado?['suscriber_discount'] ?? 0;
    }
    double codeDiscount = 0;
    if (ticket.discountCode != null) {
      codeDiscount = ticket.discountCode!.descuento;
    }
    final double discountValue = attendee.finalPrice * subscriberDiscount / 100;
    final double codeDiscountValue =
        codeDiscount / calculateTotalTickets(ticket);

    return ((attendee.finalPrice - discountValue - codeDiscountValue));
  }
}
