import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/subscriber_info_screen.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/subscription_checkout_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/src/presentation/widgets/subscription_purchase_resume.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubscriptionBuyingScreen extends ConsumerStatefulWidget {
  const SubscriptionBuyingScreen({
    super.key,
    required this.userData,
    required this.subscription,
  });

  final Subscription subscription;
  final User userData; // Datos del usuario actual, si es necesario

  @override
  SubscriptionBuyingScreenState createState() =>
      SubscriptionBuyingScreenState();
}

class SubscriptionBuyingScreenState
    extends ConsumerState<SubscriptionBuyingScreen> {
  late SubscriptionCart subscriptionCart;
  int? subscriberOption; // 0 = para mí, 1 = para otra persona

  bool get isAbonado => widget.userData.abonado != null;

  /// Verifica si ya existe una suscripción marcada como "main" (para el usuario actual)
  bool get hasMainSubscription => subscriptionCart.individualSubscriptions.any(
    (subscription) => subscription.isMainSubscriber == true,
  );

  @override
  void initState() {
    super.initState();
    subscriptionCart = SubscriptionCart.fromSubscription(widget.subscription);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.lightModeBackground,
        appBar: AppBar(
          centerTitle: false,
          title: Text(
            'Compra de abonado',
            style: robotoTitleLargeStyle(context),
          ),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          backgroundColor: AppTheme.lightModeBackground,
        ),
        body: Padding(
          padding: GlobalWidgets.pagePadding(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header con información de la suscripción
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: widget.subscription.colorAsColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightModeBlack.withValues(alpha: 0.1),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.subscription.nombre,
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: size.height * 0.07,
                        width: size.height * 0.07,
                        child: PredefinedImage(
                          imgUrl: widget.subscription.logoUrl ?? "",
                          imgId: widget.subscription.id,
                          removeBackground: true,
                          imgAsset: 'assets/images/team_logo.png',
                        ),
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 15),
                    ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(0),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: subscriptionCart.items.length,
                      itemBuilder: (context, index) {
                        final item = subscriptionCart.items[index];

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: size.width * 0.35,
                                    child: Text(
                                      item.categoria.contains('Tercera')
                                          ? 'Tercera edad y personas con discapacidad'
                                          : item.categoria,
                                      style: robotoLabelLargeStyle(
                                        context,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (item.rangoEdad != null)
                                    Text(
                                      '(${item.rangoEdad})',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                        color: AppTheme.lightModeBlack
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                '\$${item.precio.toStringAsFixed(2)}',
                                style: robotoTitleSmallStyle(
                                  context,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(width: 20),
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
                                        onPressed: item.cantidad > 0
                                            ? () {
                                                setState(() {
                                                  _handleRemoveSubscription(
                                                    item,
                                                  );
                                                });
                                              }
                                            : null,
                                        icon: const Icon(Icons.remove),
                                        color: AppTheme.lightModeBlack,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 50,
                                      child: Text(
                                        item.cantidad.toString(),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 40,
                                      child: IconButton(
                                        onPressed: () async {
                                          await _handleAddSubscription(item);
                                        },
                                        icon: const Icon(Icons.add),
                                        iconSize: 20,
                                        color: AppTheme.lightModeBlue,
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
                    const SizedBox(height: 15),

                    // Resumen de compra
                    if (subscriptionCart.hasSelectedItems ||
                        subscriptionCart.individualSubscriptions.isNotEmpty)
                      SubscriptionPurchaseResume(
                        initiallyExpanded: true,
                        subscriptionLocality: widget.subscription.nombre,
                        subscriptionCart: subscriptionCart,
                      ),
                  ],
                ),
                const SizedBox(height: 30),

                SizedBox(
                  height: 50,
                  width: size.width * 0.4,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor:
                          (subscriptionCart.hasSelectedItems ||
                              subscriptionCart
                                  .individualSubscriptions
                                  .isNotEmpty)
                          ? AppTheme.lightModeBlue
                          : AppTheme.lightModeGrey2,
                      backgroundColor:
                          (subscriptionCart.hasSelectedItems ||
                              subscriptionCart
                                  .individualSubscriptions
                                  .isNotEmpty)
                          ? AppTheme.lightModeBlue
                          : AppTheme.lightModeGrey2,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed:
                        (subscriptionCart.hasSelectedItems ||
                            subscriptionCart.individualSubscriptions.isNotEmpty)
                        ? () async {
                            // Aquí puedes proceder con el pago
                            await _goToPayment(context);
                          }
                        : null,
                    icon: Icon(
                      Icons.account_balance_wallet_outlined,
                      color:
                          (subscriptionCart.hasSelectedItems ||
                              subscriptionCart
                                  .individualSubscriptions
                                  .isNotEmpty)
                          ? AppTheme.lightModeBackground
                          : AppTheme.lightModeGrey,
                    ),
                    label: Text(
                      'Ir a pagar',
                      style: robotoStyle(
                        600,
                        15,
                        color:
                            (subscriptionCart.hasSelectedItems ||
                                subscriptionCart
                                    .individualSubscriptions
                                    .isNotEmpty)
                            ? AppTheme.lightModeBackground
                            : AppTheme.lightModeGrey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Maneja la lógica principal al agregar una suscripción
  Future<void> _handleAddSubscription(SubscriptionCartItem item) async {
    // Convertir SubscriptionCartItem a PrecioCategoria para mantener compatibilidad
    final categoria = PrecioCategoria(
      id: item.categoriaId,
      category: item.categoria,
      mainCategory: false, // Por defecto false
      price: item.precio,
      ageRange: item.rangoEdad,
    );

    if (isAbonado ||
        hasMainSubscription ||
        categoria.category.toLowerCase().contains('niño')) {
      await _navigateToSubscriberInfo(categoria);
    } else {
      // Si no es abonado y no tiene suscripción main, mostrar modal de confirmación
      final size = MediaQuery.sizeOf(context);
      await _showSubscriptionAdditionModal(size, categoria);
    }
  }

  /// Maneja la lógica principal al remover una suscripción
  void _handleRemoveSubscription(SubscriptionCartItem item) async {
    final size = MediaQuery.sizeOf(context);
    // Si hay suscripciones individuales para esta categoría, mostrar diálogo de confirmación
    final individualSubscriptionsForCategory = subscriptionCart
        .individualSubscriptions
        .where((individual) => individual.categoriaId == item.categoriaId)
        .toList();

    if (individualSubscriptionsForCategory.isNotEmpty) {
      // Mostrar diálogo de confirmación con detalles
      final shouldRemove = await GlobalWidgets.showConfirmationModal(
        context,
        title: "¿Eliminar abonado?",
        content:
            "¿Estás seguro que quieres eliminar el abonado (${individualSubscriptionsForCategory.last.displayName}) de tu lista de compra?",
        confirmText: "Eliminar abonado",
        cancelText: "Cancelar",
        height: size.height * 0.32,
      );

      if (shouldRemove == true) {
        setState(() {
          // Eliminar la suscripción individual más reciente
          final lastSubscription = individualSubscriptionsForCategory.last;
          subscriptionCart.eliminarSuscripcionIndividual(lastSubscription.id);

          // Decrementar la cantidad en el carrito
          subscriptionCart.decrementarItem(item.categoriaId);
        });
      }
    } else {
      // Si no hay suscripciones individuales, solo decrementar la cantidad
      setState(() {
        subscriptionCart.decrementarItem(item.categoriaId);
      });
    }
  }

  Future<void> _showSubscriptionAdditionModal(
    Size size,
    PrecioCategoria categoria,
  ) async {
    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return SizedBox(
              height: size.height * 0.4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setStateModal(() {
                            subscriberOption = null; // Reiniciar opción
                          });
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    Text(
                      '¿A quién vas a abonar?',
                      style: robotoTitleLargeStyle(
                        context,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Opción "A mí"
                    GestureDetector(
                      onTap: () => setStateModal(() {
                        subscriberOption = 0;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          border: subscriberOption == 0
                              ? Border.all(
                                  color: AppTheme.lightModeBlue,
                                  width: 2,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          color: subscriberOption == 0
                              ? AppTheme.lightModeBlue.withValues(alpha: 0.1)
                              : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.person_circle,
                              color: AppTheme.lightModeBlack,
                              size: 35,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'A mí',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: subscriberOption == 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: subscriberOption == 0
                                    ? AppTheme.lightModeBlue
                                    : Colors.black,
                              ),
                            ),
                            const Spacer(),
                            if (subscriberOption == 0)
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Icon(
                                  Icons.check_circle_outlined,
                                  color: AppTheme.lightModeBlue,
                                  size: 30,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => setStateModal(() {
                        subscriberOption = 1;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          border: subscriberOption == 1
                              ? Border.all(
                                  color: AppTheme.lightModeBlue,
                                  width: 2,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          color: subscriberOption == 1
                              ? AppTheme.lightModeBlue.withValues(alpha: 0.1)
                              : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.supervised_user_circle,
                              color: AppTheme.lightModeBlack,
                              size: 35,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'A otra persona',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: subscriberOption == 1
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: subscriberOption == 1
                                    ? AppTheme.lightModeBlue
                                    : Colors.black,
                              ),
                            ),
                            const Spacer(),
                            if (subscriberOption == 1)
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Icon(
                                  Icons.check_circle_outlined,
                                  color: AppTheme.lightModeBlue,
                                  size: 30,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: size.width,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.lightModeBlue,
                          disabledBackgroundColor: AppTheme.lightModeGrey2,
                        ),
                        onPressed: subscriberOption != null
                            ? () async {
                                Navigator.pop(context);

                                if (subscriberOption == 0) {
                                  // Para mí - usar datos del usuario actual
                                  await _addSubscriptionForSelf(categoria);
                                } else {
                                  // Para otra persona - ir a pantalla de información
                                  await _navigateToSubscriberInfo(categoria);
                                }
                                subscriberOption = null; // Reiniciar opción
                              }
                            : null,
                        child: Text(
                          "Continuar",
                          style: robotoLabelLargeStyle(
                            context,
                            fontWeight: FontWeight.w600,
                            color: subscriberOption != null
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

  /// Agrega una suscripción para el usuario actual (cuando selecciona "Para mí")
  Future<void> _addSubscriptionForSelf(PrecioCategoria categoria) async {
    final userData = await _getCurrentUserData();

    setState(() {
      // Crear una nueva suscripción individual
      final individualSubscription = SubscriptionIndividual.fromPrecioCategoria(
        categoria,
        widget.subscription.id,
        widget.userData.id,
      );

      // Actualizar información del suscriptor
      individualSubscription.updateSubscriberInfo(
        name: userData['name'],
        lastName: userData['lastName'],
        documentType: userData['documentType'],
        documentId: userData['documentId'],
        cellphone: userData['cellphone'],
        email: userData['email'],
        isMain: true,
        isChild:
            categoria.category.toLowerCase().contains('niño') ||
            categoria.category.toLowerCase().contains('juvenil'),
      );

      // Agregar al carrito con validación
      final resultado = subscriptionCart
          .agregarSuscripcionIndividualConValidacion(individualSubscription);

      if (!resultado.isValid) {
        // Mostrar error si no se pudo agregar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                resultado.message,
                style: robotoStyle(400, 14, color: Colors.white),
              ),
            ),
          );
        }
        return;
      }

      subscriptionCart.incrementarItem(categoria.id);
    });

    // Mostrar mensaje de confirmación
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.lightModeSuccessGreen,
          content: Text(
            'Abono agregado para ti',
            style: robotoStyle(400, 14, color: Colors.white),
          ),
        ),
      );
    }
  }

  /// Navega a la pantalla de información del abonado
  Future<void> _navigateToSubscriberInfo(PrecioCategoria categoria) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => SubscriberInfoScreen(
          subscription: widget.subscription,
          categoryItem: categoria,
          subscriptionCart: subscriptionCart,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        // Crear una nueva suscripción individual
        final individualSubscription =
            SubscriptionIndividual.fromPrecioCategoria(
              categoria,
              widget.subscription.id,
              widget.userData.id,
            );

        // Actualizar información del suscriptor
        individualSubscription.updateSubscriberInfo(
          name: result['name'] ?? '',
          lastName: result['lastName'] ?? '',
          documentType: result['documentType'] ?? '',
          documentId: result['documentId'] ?? '',
          cellphone: result['cellphone'] ?? '',
          email: result['email'] ?? '',
          isMain: result['isMain'] ?? false,
          isChild: result['isChild'] ?? false,
        );

        // Agregar al carrito con validación
        final resultado = subscriptionCart
            .agregarSuscripcionIndividualConValidacion(individualSubscription);

        if (!resultado.isValid) {
          // Mostrar error si no se pudo agregar
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red,
                content: Text(
                  resultado.message,
                  style: robotoStyle(400, 14, color: Colors.white),
                ),
              ),
            );
          }
          return;
        }

        // Si se agregó exitosamente, también incrementar la cantidad en el carrito
        subscriptionCart.incrementarItem(categoria.id);
      });

      // Mostrar mensaje de confirmación solo si se agregó exitosamente
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.lightModeSuccessGreen,
            content: Text(
              'Abono agregado para ${result['name']} ${result['lastName']}',
              style: robotoStyle(400, 14, color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  /// Obtiene los datos del usuario actual
  Future<Map<String, dynamic>> _getCurrentUserData() async {
    return {
      'name': widget.userData.nombres,
      'lastName': widget.userData.apellidos,
      'documentType': widget.userData.tipoDocumento,
      'documentId': widget.userData.numDocumento,
      'cellphone': widget.userData.celular,
      'email': widget.userData.email,
    };
  }

  Future<void> _goToPayment(BuildContext context) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SubscriptionCheckoutScreen(
          subscriptionCart: subscriptionCart,
          subscription: widget.subscription,
        ),
      ),
    );
  }
}
