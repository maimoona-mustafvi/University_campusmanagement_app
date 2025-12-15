import 'package:flutter/material.dart';
import '../models/marketplace_models.dart';

class NewListingDialog extends StatefulWidget {
  const NewListingDialog({super.key});
  @override
  State<NewListingDialog> createState() => _NewListingDialogState();
}

class _NewListingDialogState extends State<NewListingDialog> {
  final _form = GlobalKey<FormState>();
  String title = '';
  String desc = '';
  String category = 'Textbooks';
  double price = 0.0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Listing'),
      content: Form(
        key: _form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(decoration: const InputDecoration(labelText: 'Title'), onSaved: (v) => title = v ?? ''),
          TextFormField(decoration: const InputDecoration(labelText: 'Description'), onSaved: (v) => desc = v ?? ''),
          // FIX: Replaced 'value' with 'initialValue' to fix the deprecation warning.
          DropdownButtonFormField<String>(
            initialValue: category, // Use initialValue instead of value
            items: ['Textbooks', 'Electronics', 'Furniture', 'Services', 'Tickets', 'Rides']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => category = v ?? category,
          ),
          TextFormField(
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
              onSaved: (v) => price = double.tryParse(v ?? '0') ?? 0),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: _save, child: const Text('Create')),
      ],
    );
  }

  void _save() {
    _form.currentState?.save();

    // FIX: Replaced ownerId with sellerId, sellerName, and added datePosted
    // based on the missing required argument errors.
    final item = MarketplaceItem(
      id: UniqueKey().toString(),
      sellerId: 'placeholder-sellerId', // Placeholder - you should get the real ID here
      sellerName: 'placeholder-SellerName', // Placeholder - you should get the real name here
      title: title,
      description: desc,
      category: category,
      price: price,
      datePosted: DateTime.now(), // Added required datePosted
    );

    Navigator.pop(context, item);
  }
}