import 'package:material_ui/material_ui.dart';

import '../service/api_service.dart';

class FoodImage extends StatelessWidget {
  final String image;

  const FoodImage(this.image, {super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        ApiService().baseUrl + image,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.fastfood, size: 60),
      ),
    );
  }
}
