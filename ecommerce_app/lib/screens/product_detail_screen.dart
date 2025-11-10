import 'package:flutter/material.dart';
import 'package:ecommerce_app/providers/cart_provider.dart'; // 1. ADD THIS
import 'package:provider/provider.dart'; // 2. ADD THIS
import 'package:ecommerce_app/main.dart'; // <-- Import is already here


// 1. This is a new StatelessWidget
class ProductDetailScreen extends StatefulWidget {

  // 2. We will pass in the product's data (the map)
  final Map<String, dynamic> productData;

  // 3. We'll also pass the unique product ID (critical for 'Add to Cart' later)
  final String productId;

  // 4. The constructor takes both parameters
  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productId,
  });

  @override
  // 2. Create the State class
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {

  // 4. ADD OUR NEW STATE VARIABLE FOR QUANTITY
  int _quantity = 1;

  // 1. ADD THIS FUNCTION
  void _incrementQuantity() {
    setState(() {
      _quantity++;
    });
  }

  // 2. ADD THIS FUNCTION
  void _decrementQuantity() {
    // We don't want to go below 1
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  // 5. The build method will go inside here
  @override
  Widget build(BuildContext context) {
    // 1. Extract data from the map for easier use
    final String name = widget.productData['name'];
    final String description = widget.productData['description'];
    final String imageUrl = widget.productData['imageUrl'];
    final double price = widget.productData['price'];

    final cart = Provider.of<CartProvider>(context, listen: false);

    // --- ADDED THIS to use theme styles ---
    final textTheme = Theme.of(context).textTheme;


    // 2. The main screen widget
    return Scaffold(
      appBar: AppBar(
        // 3. Show the product name in the top bar
        title: Text(name),
      ),
      // 4. This allows scrolling if the description is very long
      body: SingleChildScrollView(
        child: Column(
          // 5. Make children fill the width
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // 6. The large product image
            Image.network(
              imageUrl,
              height: 300, // Give it a fixed height
              fit: BoxFit.cover, // Make it fill the space
              // 7. Add the same loading/error builders as the card
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return SizedBox(
                  height: 300,
                  // --- AESTHETIC CHANGE ---
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: kDeepSkyBlue,
                    ),
                  ),
                  // --- END OF CHANGE ---
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: Icon(Icons.broken_image, size: 100)),
                );
              },
            ),

            // 8. A Padding widget to contain all the text
            Padding(
              // --- AESTHETIC CHANGE (more vertical space) ---
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 9. Product Name (large font)
                  Text(
                    name,
                    // --- AESTHETIC CHANGE ---
                    style: textTheme.displaySmall?.copyWith(
                      color: kPrimaryText, // Use new theme text color
                    ),
                    // --- END OF CHANGE ---
                  ),
                  const SizedBox(height: 12), // <-- CHANGED from 8

                  // 10. Price (large font, different color)
                  Text(
                    '₱${price.toStringAsFixed(2)}',
                    // --- AESTHETIC CHANGE (using your theme color) ---
                    style: textTheme.headlineMedium?.copyWith(
                      color: kDeepSkyBlue, // Use new theme color
                      fontWeight: FontWeight.w700,
                    ),
                    // --- END OF CHANGE ---
                  ),
                  const SizedBox(height: 24), // <-- CHANGED from 16

                  // 11. A horizontal dividing line
                  const Divider(thickness: 1),
                  const SizedBox(height: 24), // <-- CHANGED from 16

                  // 12. The full description
                  Text(
                    'About this item',
                    // --- AESTHETIC CHANGE ---
                    style: textTheme.titleLarge?.copyWith(
                      color: kPrimaryText, // Use new theme text color
                      fontWeight: FontWeight.bold,
                    ),
                    // --- END OF CHANGE ---
                  ),
                  const SizedBox(height: 12), // <-- CHANGED from 8
                  Text(
                    description,
                    // --- AESTHETIC CHANGE ---
                    style: textTheme.bodyLarge?.copyWith(
                      color: kPrimaryText.withOpacity(0.8), // Use new theme text color
                      height: 1.5,
                    ),
                    // --- END OF CHANGE ---
                  ),
                  const SizedBox(height: 30),

                  // ... (Name, Price, Divider, Description... all the same)

                  // 4. --- ADD THIS NEW SECTION ---
                  //    (before the "Add to Cart" button)
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 5. DECREMENT BUTTON
                      IconButton.filledTonal(
                        icon: const Icon(Icons.remove),
                        onPressed: _decrementQuantity,
                        style: IconButton.styleFrom(
                          backgroundColor: kThistle, // Light purple
                          foregroundColor: kPrimaryText.withOpacity(0.7),
                        ),
                      ),

                      // 6. QUANTITY DISPLAY
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24), // <-- CHANGED from 20
                        child: Text(
                          '$_quantity', // 7. Display our state variable
                          // --- AESTHETIC CHANGE ---
                          style: textTheme.headlineSmall?.copyWith(color: kPrimaryText), // Use new theme text color
                          // --- END OF CHANGE ---
                        ),
                      ),

                      // 8. INCREMENT BUTTON
                      IconButton.filled(
                        icon: const Icon(Icons.add),
                        onPressed: _incrementQuantity,
                        style: IconButton.styleFrom(
                          backgroundColor: kPalatinateBlue.withOpacity(0.5), // Light purple
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30), // <-- CHANGED from 20


                  // 13. The "Add to Cart" button (UI ONLY)
                  // It doesn't do anything... yet.
                  // --- ADDED THIS to make button full-width ---
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(


                      onPressed: () {
                        // 4. THIS IS THE NEW LOGIC!
                        // Call the addItem function from our provider
                        cart.addItem(
                          widget.productId,
                          name,
                          price,
                          _quantity, // 11. Pass the selected quantity
                        );

                        // 5. Show a confirmation pop-up
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            // --- AESTHETIC CHANGE ---
                            backgroundColor: kPrimaryText, // Use new theme text color
                            content: Text(
                              'Added $_quantity x $name to cart!',
                              style: const TextStyle(color: Colors.white), // Use new theme text color
                            ),
                            // --- END OF CHANGE ---
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },

                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: const Text('Add to Cart'),
                      style: ElevatedButton.styleFrom(

                          backgroundColor: kRuddyBlue, // Use theme color
                          foregroundColor: Colors.white, // Explicitly set text color

                        padding: const EdgeInsets.symmetric(vertical: 20), // <-- CHANGED from 16
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold, // <-- ADDED this
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20), // <-- ADDED this for bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}