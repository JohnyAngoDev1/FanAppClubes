import 'dart:convert';
import 'dart:developer';
import 'package:fan_app_base/src/data/api/tickets/tickets_api_service.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final allTicketsProvider = FutureProvider.autoDispose
    .family<TicketEntry?, String>((ref, matchId) async {
      final result = await TicketsApiService.fetchAllTickets();
      List<TicketEntry> tickets = [];
      if (result["response"] ?? false) {
        tickets = parseTickets(jsonEncode(result));
        // get the ticket for the match
        return tickets.firstWhere((ticket) => ticket.match.id == matchId);
      } else {
        final String message =
            result["message"] ?? result["error"] ?? "Error desconocido";
        throw Exception(message);
      }
    });

final ticketFilterProvider =
    FutureProvider.family<List<TicketEntry>?, Map<String, dynamic>>((
      ref,
      filter,
    ) async {
      try {
        final result = await TicketsApiService.getTicketFilter(
          filter,
          self: true,
        );

        List<TicketEntry> tickets = [];

        if (result["response"] ?? false) {
          tickets = parseTickets(jsonEncode(result));
          log("Tickets: ${jsonEncode(tickets.toList())}");
          return tickets;
        } else {
          final String message =
              result["message"] ?? result["error"] ?? "Error desconocido";
          throw Exception(message);
        }
      } catch (e) {
        throw Exception(e);
      }
    });
