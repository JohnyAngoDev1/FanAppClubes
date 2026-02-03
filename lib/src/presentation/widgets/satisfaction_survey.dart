import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';

class SatisfactionSurvey extends StatefulWidget {
  const SatisfactionSurvey({super.key, required this.onSubmit});

  final Future<void> Function(int rating, String comment) onSubmit;

  @override
  State<SatisfactionSurvey> createState() => _SatisfactionSurveyState();
}

class _SatisfactionSurveyState extends State<SatisfactionSurvey> {
  int? _selectedRating;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Column(
      children: [
        const SizedBox(height: 20),
        Divider(
          color: AppTheme.lightModeGrey2,
          height: 1,
          thickness: 1,
          indent: size.width * 0.05,
          endIndent: size.width * 0.05,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "¿Qué tan satisfecho(a) estás con la compra de entradas?",
            style: robotoTitleSmallStyle(context),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        // Stars rating
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final rating = index + 1;
            final isSelected = _selectedRating == rating;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedRating = rating;
                      });
                    },
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF4A5568)
                            : const Color(0xFFE5E7EB),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSelected ? Icons.star : Icons.star_border,
                        color: isSelected
                            ? Colors.white
                            : AppTheme.lightModeBlue,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$rating',
                    style: robotoStyle(400, 14, color: AppTheme.lightModeBlack),
                  ),
                  if (rating == 1 || rating == 5) ...[
                    const SizedBox(height: 2),
                    SizedBox(
                      width: 60,
                      child: Text(
                        rating == 1 ? 'Muy\ninsatisfecho' : 'Muy\nSatisfecho',
                        style: robotoStyle(
                          400,
                          10,
                          color: AppTheme.lightModeBlack,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ] else
                    const SizedBox(height: 24),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 20),
        // Comment text field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _commentController,
                enabled: _selectedRating != null,
                maxLines: 4,
                style: robotoBodyMediumStyle(
                  context,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  label: Text(
                    _selectedRating == null
                        ? 'Por favor, selecciona una calificación para poder comentar tu experiencia.'
                        : _selectedRating! < 4
                        ? '¿Qué harías para mejorar esta experiencia?'
                        : "¿Qué harías para que tu experiencia sea aún mejor?",
                    style: robotoLabelLargeStyle(
                      context,
                      fontWeight: FontWeight.w400,
                      color: _selectedRating != null
                          ? AppTheme.lightModeBlack
                          : AppTheme.lightModeGrey,
                    ),
                  ),
                  hintText: 'Comentarios',
                  hintStyle: robotoBodyMediumStyle(
                    context,
                    fontWeight: FontWeight.w300,
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.auto,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppTheme.lightModeGrey2),
                  ),
                  contentPadding: const EdgeInsets.all(8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Submit button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: size.width,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A5568),
                disabledBackgroundColor: AppTheme.lightModeGrey2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _selectedRating != null && !_isSubmitting
                  ? () async {
                      setState(() {
                        _isSubmitting = true;
                      });
                      try {
                        await widget.onSubmit(
                          _selectedRating!,
                          _commentController.text.trim(),
                        );
                      } finally {
                        if (mounted) {
                          setState(() {
                            _isSubmitting = false;
                          });
                        }
                      }
                    }
                  : null,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      _selectedRating != null && _selectedRating! < 4
                          ? 'Enviar'
                          : 'Siguiente',
                      style: robotoStyle(
                        600,
                        16,
                        color: _selectedRating != null
                            ? Colors.white
                            : AppTheme.lightModeGrey,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
