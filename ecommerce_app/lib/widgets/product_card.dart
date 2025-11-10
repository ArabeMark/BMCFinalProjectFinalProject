import 'package:flutter/material.dart';
import 'package:ecommerce_app/main.dart';
// --- 1. THIS IMPORT IS THE FIX ---
import 'package:cached_network_image/cached_network_image.dart';

class ProductCard extends StatelessWidget {

  final String productName;
  final double price;
  final String imageUrl;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });


  @override
  Widget build(BuildContext context) {
    // 1. The Card will get its style from our new 'cardTheme'
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        // 2. The theme's 'clipBehavior' will handle the clipping
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 3. This Expanded makes the image take up most of the space
            Expanded(
              flex: 3, // Give the image 3 "parts" of the space
              // --- 2. THIS WIDGET IS THE FIX ---
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                // This is the loading spinner
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(
                    color: kPalatinateBlue,
                  ),
                ),
                // This is the error icon
                errorWidget: (context, url, error) => const Center(
                  child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                ),
              ),
              // --- END OF FIX ---
            ),

            // 4. This Expanded holds the text
            Expanded(
              flex: 2, // Give the text 2 "parts" of the space
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Product Name
                    Text(
                      productName,
                      // --- AESTHETIC CHANGE ---
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kPrimaryText, // Use new theme text color
                        fontWeight: FontWeight.bold,
                      ),
                      // --- END OF CHANGE ---
                      maxLines: 2, // Allow two lines for the name
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(), // 5. Pushes the price to the bottom

                    // Price
                    Text(
                      '₱${price.toStringAsFixed(2)}',
                      // --- AESTHETIC CHANGE ---
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kPalatinateBlue, // Use new primary color
                        fontWeight: FontWeight.w800,
                      ),
                      // --- END OF CHANGE ---
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}