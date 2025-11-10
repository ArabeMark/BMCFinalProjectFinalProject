import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ecommerce_app/main.dart'; // <-- ADDED THIS

class OrderCard extends StatelessWidget {
  // 2. We'll pass in the entire order data map
  final Map<String, dynamic> orderData;

  const OrderCard({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    // 3. Safely get the timestamp
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate;

    if (timestamp != null) {
      // 4. Use DateFormat to make it readable
      //    (e.g., "11/06/2025 - 10:51 AM")
      formattedDate =
          DateFormat('MM/dd/yyyy - hh:mm a').format(timestamp.toDate());
    } else {
      formattedDate = 'Date not available';
    }

    // 5. Use a Card for a nice UI
    return Card(
      // --- AESTHETIC CHANGE ---
      // Removed margin and elevation to use the global theme from main.dart
      // --- END OF CHANGE ---
      child: Padding(
        padding: const EdgeInsets.all(16.0), // <-- CHANGED from 12
        // 6. Use a ListTile for clean, structured content
        child: ListTile(
          // 7. Title: Total Price
          title: Text(
            'Total: ₱${(orderData['totalPrice'] as double).toStringAsFixed(2)}',
            // --- AESTHETIC CHANGE ---
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: kDeepSkyBlue, // Use new primary color
              fontWeight: FontWeight.bold,
            ),
            // --- END OF CHANGE ---
          ),

          // 8. Subtitle: Item count and Status
          subtitle: Text(
            'Items: ${orderData['itemCount']}\n'
                'Status: ${orderData['status']}',
            // --- AESTHETIC CHANGE ---
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: kPrimaryText.withOpacity(0.7),
            ),
            // --- END OF CHANGE ---
          ),

          // 9. Trailing: The formatted date
          trailing: Text(
            formattedDate,
            // --- AESTHETIC CHANGE ---
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kPrimaryText.withOpacity(0.5),
            ),
            // --- END OF CHANGE ---
          ),

          // 10. Allows the subtitle to have 2 lines
          isThreeLine: true,
        ),
      ),
    );
  }
}