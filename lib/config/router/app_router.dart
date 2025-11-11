import 'dart:convert';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/ui/home/screens/home_screen.dart';
import 'package:fan_app_base/src/presentation/ui/login/views/login_view.dart';
import 'package:fan_app_base/src/presentation/ui/splash/splash_screen.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/tickets_buying_screen.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/tickets_details_screen.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/tickets_info_screen.dart';
import 'package:fan_app_base/src/presentation/ui/update/update_screen.dart';
import 'package:go_router/go_router.dart';
import '../../src/domain/models/match.dart' as mtch;
import '../../src/presentation/ui/invoice/screens/invoice_data_screen.dart';
import '../../src/presentation/ui/tickets/ticket_details_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  navigatorKey: navigatorKey,
  routes: [
    GoRoute(
      path: '/splash',
      name: SplashScreen.name,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/tickets-info',
      name: TicketsInfoScreen.name,
      builder: (context, state) {
        final matchDetails = state.uri.queryParameters['match_details']!;
        final ticketsCount = state.uri.queryParameters['tickets_count'];
        final match = mtch.Match.fromJson(jsonDecode(matchDetails));
        return TicketsInfoScreen(
          match: match,
          ticketsCount: ticketsCount != null ? int.parse(ticketsCount) : 0,
        );
      },
    ),
    GoRoute(
      path: '/tickets-buying',
      name: TicketsBuyingScreen.name,
      builder: (context, state) {
        final ticketObj = state.uri.queryParameters['ticket']!;
        final ticketDecoded = jsonDecode(ticketObj);
        final ticket = TicketEntry.fromJson(
          Map<String, dynamic>.from(ticketDecoded),
        );
        return TicketsBuyingScreen(ticket: ticket);
      },
    ),
    GoRoute(
      path: '/ticket-details',
      name: TicketDetailsScreen.name,
      builder: (context, state) {
        final ticketObj = state.uri.queryParameters['ticket']!;
        final ticketDecoded = jsonDecode(ticketObj);
        final ticket = TicketEntry.fromJson(
          Map<String, dynamic>.from(ticketDecoded),
        );
        return TicketDetailsScreen(ticket: ticket);
      },
    ),
    GoRoute(
      path: '/tickets-details',
      name: TicketsDetailsScreen.name,
      builder: (context, state) {
        final ticketObj = state.uri.queryParameters['tickets']!;
        final tickets = parseTickets(ticketObj);
        return TicketsDetailsScreen(tickets: tickets);
      },
    ),
    GoRoute(
      path: '/invoice-data',
      name: InvoiceDataScreen.name,
      builder: (context, state) {
        final ticketObj = state.uri.queryParameters['ticket']!;
        final ticketDecoded = jsonDecode(ticketObj);
        final ticket = TicketEntry.fromJson(
          Map<String, dynamic>.from(ticketDecoded),
        );
        return InvoiceDataScreen(ticket: ticket);
      },
    ),
    GoRoute(
      path: '/login',
      name: LoginView.name,
      builder: (context, state) => LoginView(),
    ),
    // GoRoute(
    //   path: '/onboarding',
    //   name: OnboardingScreen.name,
    //   builder: (context, state) => const OnboardingScreen(),
    // ),
    // GoRoute(
    //   path: '/login',
    //   name: LoginScreen.name,
    //   builder:
    //       (context, state) =>
    //           LoginScreen(message: state.uri.queryParameters['message'] ?? ''),
    // ),
    // GoRoute(
    //   path: '/register',
    //   name: RegisterScreen.name,
    //   builder: (context, state) {
    //     final queryParameters = state.uri.queryParameters;
    //     if (kDebugMode) {
    //       print(queryParameters);
    //     }
    //     final userEmail = queryParameters['userEmail'] ?? '';
    //     final userName = queryParameters['userName'] ?? '';
    //     final userLastName = queryParameters['userLastName'] ?? '';
    //     final userPhotoUrl = queryParameters['userPhotoUrl'] ?? '';
    //     final googleId = queryParameters['googleId'] ?? '';
    //     final facebookId = queryParameters['facebookId'] ?? '';
    //     final appleId = queryParameters['appleId'] ?? '';

    //     return RegisterScreen(
    //       userEmail: userEmail,
    //       userName: userName,
    //       userLastName: userLastName,
    //       userPhotoUrl: userPhotoUrl,
    //       googleId: googleId,
    //       facebookId: facebookId,
    //       appleId: appleId,
    //     );
    //   },
    // ),
    GoRoute(
      path: '/',
      name: HomeScreen.name,
      builder: (context, state) => HomeScreen(),
      // routes: [
      //   GoRoute(
      //     path: 'orders', // Relative path under /home
      //     builder: (context, state) => OrdersScreen(),
      //     routes: [
      //       GoRoute(
      //         path: 'order/:orderId', // Relative path under /home/orders
      //         builder: (context, state) {
      //           final serviceId =
      //               state.pathParameters['orderId']!; // Access path parameter
      //           return OrderDetailsScreen(serviceId: serviceId);
      //         },
      //         routes: [
      //           GoRoute(
      //             path: 'chat/:serviceId', // Relative path under /home/orders
      //             builder: (context, state) {
      //               final serviceId =
      //                   state
      //                       .pathParameters['serviceId']!; // Access path parameter
      //               return ChatScreen(
      //                 serviceId: serviceId,
      //                 chatTitle: "Praderas del Inga",
      //               );
      //             },
      //           ),
      //         ],
      //       ),
      //     ],
      //   ),
      // ],
    ),
    // GoRoute(
    //   path: '/forgot_password',
    //   name: ForgotPasswordScreen.name,
    //   builder: (context, state) => const ForgotPasswordScreen(),
    // ),
    // GoRoute(
    //   path: '/new_password',
    //   name: NewPasswordScreen.name,
    //   builder: (context, state) {
    //     final uri = state.uri;
    //     final queryParameters = uri.queryParameters;
    //     final email = queryParameters['email']!;

    //     return NewPasswordScreen(email: email);
    //   },
    // ),
    // GoRoute(
    //   path: '/notifications',
    //   name: NotificationsScreen.name,
    //   builder: (context, state) => NotificationsScreen(),
    // ),
  ],
);

final updateRouter = GoRouter(
  initialLocation: '/update',
  navigatorKey: navigatorKey,
  routes: [
    GoRoute(
      path: '/update',
      name: UpdateScreen.name,
      builder: (context, state) => UpdateScreen(
        storeUrl: SharedService.storeUrl,
        storeVersion: SharedService.storeVersion,
      ),
    ),
  ],
  redirect: (context, state) async {
    return null;
  },
);
