import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/presentation/providers/subscriptions/subscriptions_provider.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/subscription_buying_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key, required this.userData});

  final User userData;

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  int selectedSubscriptionIndex = 0;
  final PageController _pageController = PageController(viewportFraction: 0.8);

  @override
  Widget build(BuildContext context) {
    final subscriptionsAsync = ref.watch(subscriptionsProvider);

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        title: Text("Añadir abonado", style: robotoTitleLargeStyle(context)),
        centerTitle: false,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: subscriptionsAsync.when(
        data: (subscriptions) {
          if (subscriptions.isEmpty) {
            return Center(
              child: Text(
                'No hay suscripciones disponibles',
                style: robotoStyle(400, 16, color: Colors.grey),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewPadding.bottom,
            ),
            child: PageView.builder(
              controller: _pageController,
              itemCount: subscriptions.length,
              itemBuilder: (context, index) {
                final plan = subscriptions[index];
                return Padding(
                  padding: index < subscriptions.length - 1
                      ? const EdgeInsets.only(right: 20)
                      : const EdgeInsets.all(0),
                  child: _buildSubscriptionCard(plan, index),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text('Error al cargar suscripciones: $error')),
      ),
    );
  }

  Widget _buildSubscriptionCard(Subscription plan, int index) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppTheme.cardsBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: plan.colorAsColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: 75,
                  height: 75,
                  child: plan.logoUrl != null
                      ? PredefinedImage(
                          imgUrl: plan.logoUrl!,
                          imgId: plan.id,
                          removeBackground: true,
                          imgAsset:
                              'assets/images/${Global.clubKey}/team_logo.png',
                        )
                      : Image.asset(
                          'assets/images/${Global.clubKey}/team_logo.png',
                        ),
                ),
                const SizedBox(height: 10),
                Text(
                  plan.nombre,
                  style: robotoStyle(600, 20, color: Colors.white),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MoneyUtils.formatCurrency(plan.adultoPrice),
                      style: robotoTitleLargeStyle(
                        context,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '\n+IVA',
                      style: robotoLabelMediumStyle(
                        context,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  'c/ Adulto',
                  style: robotoLabelLargeStyle(
                    context,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                _buildAgeCategory(
                  'Juvenil (12-17 años)',
                  plan.juvenilPrice,
                  Colors.white,
                ),

                const SizedBox(height: 10),
                _buildAgeCategory(
                  'Niños (4-11 años)',
                  plan.ninePrice,
                  Colors.white,
                ),
                const SizedBox(height: 10),

                _buildAgeCategory(
                  'Tercera edad y personas con discapacidad',
                  plan.terceraEdadPrice,
                  Colors.white,
                ),
                // const SizedBox(height: 10),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Beneficios',
                    style: robotoTitleSmallStyle(
                      context,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: ListView.builder(
                      itemCount: plan.beneficiosTextos.length,
                      itemBuilder: (context, benefitIndex) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "• ",
                                      style: TextStyle(fontSize: 18, height: 1),
                                    ),
                                    Expanded(
                                      child: Text(
                                        plan.beneficiosTextos[benefitIndex],
                                        style: robotoLabelLargeStyle(context),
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
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SubscriptionBuyingScreen(
                            subscription: plan,
                            userData: widget.userData,
                          ),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: plan.colorAsColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Seleccionar',
                        style: robotoStyle(600, 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeCategory(String title, double price, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: robotoLabelLargeStyle(
              context,
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        SizedBox(
          width: 100,
          child: Text(
            MoneyUtils.formatCurrency(price),
            textAlign: TextAlign.right,
            style: robotoTitleSmallStyle(
              context,
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
