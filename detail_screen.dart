import 'package:flutter/material.dart';
import 'menu_item.dart';

class DetailScreen extends StatelessWidget {
  final MenuItem item;
  const DetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name, style: const TextStyle(color: Colors.white)),
        backgroundColor: theme.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // PHOTO AT TOP (BoxFit.contain)
            Image.network(
              item.imageUrl,
              height: 250,
              fit: BoxFit.contain, 
              errorBuilder: (_, __, ___) => Container(
                height: 250,
                color: Colors.grey.shade300,
                child: const Center(child: Icon(Icons.broken_image, size: 60, color: Colors.grey)),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.headlineLarge!.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor)),
                  const Divider(height: 30),

                  // DESCRIPTION
                  Text('Description:', style: theme.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 8),
                  Text(item.description, style: const TextStyle(fontSize: 16, height: 1.5)),
                  
                  const SizedBox(height: 30),
                  
                  // PRICE AT BOTTOM
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Price:', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}