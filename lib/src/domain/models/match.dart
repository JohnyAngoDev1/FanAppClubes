import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class Match {
  final String id;
  final int season;
  final DateTime date;
  final Map<String, dynamic>? company;
  final TimeOfDay? hour;
  final String? venueName;
  final String venueCity;
  final String venueTitle;
  final String status;
  final Team homeTeam;
  final Team awayTeam;
  final Goals goals;
  final Score? score;
  final List<Ticket> tickets;
  final bool isLocal;
  final bool availableForPurchase;
  final String authAforo;
  final String authEmision;

  Match({
    required this.id,
    required this.season,
    required this.date,
    this.company,
    this.venueName,
    required this.venueCity,
    required this.venueTitle,
    required this.status,
    required this.homeTeam,
    required this.awayTeam,
    required this.goals,
    this.hour,
    this.score,
    this.isLocal = false,
    this.availableForPurchase = false,
    required this.tickets,
    this.authAforo = '',
    this.authEmision = '',
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['_id'];
      final season = json['season'];
      final dateUtc = DateTime.parse(json['date']);
      final company =
          json['empresa'] != null && json['empresa'] is! String
              ? Map<String, dynamic>.from(json['empresa'])
              : null;

      final date = DateTime(
        dateUtc.year,
        dateUtc.month,
        dateUtc.day,
        dateUtc.hour,
        dateUtc.minute,
        dateUtc.second,
      );
      final hour =
          json['hour'] != null
              ? TimeOfDay(
                hour:
                    int.tryParse(
                      json['hour'].toString().split(':')[0].padLeft(2, '0'),
                    ) ??
                    0,
                minute:
                    int.tryParse(
                      json['hour'].toString().split(':')[1].padLeft(2, '0'),
                    ) ??
                    0,
              )
              : null;
      final venueName = json['venue_name'];
      final venueCity = json['venue_city'];
      final venueTitle = json['venue_title'] ?? "";
      final status = json['status'];
      final teams = json['teams'];
      if (teams == null || teams['home'] == null || teams['away'] == null) {
        throw Exception("Missing 'teams.home' or 'teams.away' in $id");
      }

      final homeTeam = Team.fromJson(teams['home']);
      final awayTeam = Team.fromJson(teams['away']);
      final goalsJson = json['goals'];
      if (goalsJson == null) throw Exception("Missing 'goals' in $id");
      final goals = Goals.fromJson(goalsJson);

      final scoreJson = json['score'];
      // if (scoreJson == null) throw Exception("Missing 'score' in $id");
      final score = scoreJson == null ? null : Score.fromJson(scoreJson);

      final ticketsJson = json['tickets'];
      if (ticketsJson == null || ticketsJson is! List) {
        throw Exception("Missing or malformed 'tickets' in $id");
      }

      final isLocal = json['isLocal'] ?? false;

      final tickets =
          ticketsJson.map<Ticket>((ticket) => Ticket.fromJson(ticket)).toList();

      final availableForPurchase =
          json['compraTicket'] ?? company?['compraTicket'] ?? false;

      return Match(
        id: id,
        season: season,
        date: date,
        hour: hour,
        company: company,
        venueName: venueName,
        venueCity: venueCity,
        status: status,
        homeTeam: homeTeam,
        venueTitle: venueTitle,
        awayTeam: awayTeam,
        goals: goals,
        score: score,
        tickets: tickets,
        isLocal: isLocal,
        availableForPurchase: availableForPurchase,
        authAforo: json['auth_aforo'] ?? '',
        authEmision: json['auth_emision'] ?? '',
      );
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('❌ Error in Match.fromJson: $e');
        print('🧾 Input JSON: $json');
        print('🔍 Stacktrace:\n$stackTrace');
      }

      rethrow; // Optional: remove if you want to silently skip errors
    }
  }

  // to JSON

  Map<String, dynamic> toJson() {
    String hourStr = '';
    String minuteStr = '';
    if (hour != null) {
      hourStr = hour!.hour.toString();
      minuteStr = hour!.minute.toString();
    }

    return {
      '_id': id,
      'season': season,
      'date': date.toIso8601String(),
      'venue_title': venueTitle,
      'venue_name': venueName,
      'empresa': company,
      'venue_city': venueCity,
      'status': status,
      'teams': {'home': homeTeam.toJson(), 'away': awayTeam.toJson()},
      'goals': goals.toJson(),
      'score': score?.toJson(),
      'hour': hour != null ? '$hourStr:$minuteStr:00' : null,
      'tickets': tickets.map((ticket) => ticket.toJson()).toList(),
      'isLocal': isLocal,
      'compraTicket': availableForPurchase,
      'auth_aforo': authAforo,
      'auth_emision': authEmision,
    };
  }

  static Match returnMockMatch() {
    return Match(
      id: "123",
      season: 2023,
      date: DateTime.now(),
      hour: TimeOfDay(hour: DateTime.now().hour, minute: DateTime.now().minute),
      venueName: "Stadium",
      venueCity: "City",
      venueTitle: "Stadium Title",
      status: "Scheduled",
      homeTeam: Team(name: "Home Team", logo: "home_logo.png"),
      awayTeam: Team(name: "Away Team", logo: "away_logo.png"),
      goals: Goals(home: 0, away: 0),
      score: Score(
        halfTime: Goals(home: 0, away: 0),
        fullTime: Goals(home: 0, away: 0),
        extraTime: Goals(home: 0, away: 0),
        penalty: Goals(home: 0, away: 0),
      ),
      tickets: [
        Ticket(
          section: "A1",
          price: 50.0,
          availableQuantity: 100,
          soldQuantity: 50,
        ),
      ],
    );
  }
}

class Team {
  final String name;
  final String logo;

  Team({required this.name, required this.logo});

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(name: json['name'] ?? "", logo: json['logo'] ?? "");
  }

  // to JSON

  Map<String, dynamic> toJson() {
    return {'name': name, 'logo': logo};
  }
}

class Goals {
  final int? home;
  final int? away;

  Goals({this.home, this.away});

  factory Goals.fromJson(Map<String, dynamic> json) {
    return Goals(
      home: json['home'] != null ? json['home'] as int : null,
      away: json['away'] != null ? json['away'] as int : null,
    );
  }

  // to JSON

  Map<String, dynamic> toJson() {
    return {'home': home, 'away': away};
  }
}

class Score {
  final Goals halfTime;
  final Goals fullTime;
  final Goals extraTime;
  final Goals penalty;

  Score({
    required this.halfTime,
    required this.fullTime,
    required this.extraTime,
    required this.penalty,
  });

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(
      halfTime: Goals.fromJson(json['halftime']),
      fullTime: Goals.fromJson(json['fulltime']),
      extraTime: Goals.fromJson(json['extratime']),
      penalty: Goals.fromJson(json['penalty']),
    );
  }

  // to JSON

  Map<String, dynamic> toJson() {
    return {
      'halftime': halfTime.toJson(),
      'fulltime': fullTime.toJson(),
      'extratime': extraTime.toJson(),
      'penalty': penalty.toJson(),
    };
  }
}

class Ticket {
  final String section;
  final double price;
  final int availableQuantity;
  final int soldQuantity;
  final bool isLocal;

  Ticket({
    required this.section,
    required this.price,
    required this.availableQuantity,
    required this.soldQuantity,
    this.isLocal = false,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      section: json['section'],
      price: double.parse(json['price']?['\$numberDecimal'] ?? '0'),
      availableQuantity: json['available_quantity'],
      soldQuantity: json['sold_quantity'],
      isLocal: json['isLocal'] ?? false,
    );
  }

  // to JSON

  Map<String, dynamic> toJson() {
    return {
      'section': section,
      'price': {'\$numberDecimal': price.toString()},
      'available_quantity': availableQuantity,
      'sold_quantity': soldQuantity,
      'isLocal': isLocal,
    };
  }

  // copyWith method
  Ticket copyWith({
    String? section,
    double? price,
    int? availableQuantity,
    int? soldQuantity,
  }) {
    return Ticket(
      section: section ?? this.section,
      price: price ?? this.price,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      soldQuantity: soldQuantity ?? this.soldQuantity,
    );
  }

  // to JSON list
  static List<Map<String, dynamic>> toJsonList(List<Ticket> tickets) {
    return tickets.map((ticket) => ticket.toJson()).toList();
  }

  // from JSON list
  static List<Ticket> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => Ticket.fromJson(json)).toList();
  }
}

List<Match> parseMatches(String responseBody) {
  final parsed = json.decode(responseBody)['data'] as List;
  return parsed.map((json) => Match.fromJson(json)).toList();
}
