import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CanteenApp());
}

class CanteenApp extends StatelessWidget {
  const CanteenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CanteenHome(),
    );
  }
}

class CanteenHome extends StatefulWidget {
  const CanteenHome({super.key});

  @override
  State<CanteenHome> createState() => _CanteenHomeState();
}

class _CanteenHomeState extends State<CanteenHome> {
  final List<Map<String, dynamic>> menu = [
    {"name": "Burger", "price": 120},
    {"name": "Pizza", "price": 250},
    {"name": "Coffee", "price": 50},
    {"name": "Tea", "price": 20},
  ];

  List<Map<String, dynamic>> cart = [];

  @override
  Widget build(BuildContext context) {
    double total = cart.fold(
      0.0,
          (sum, item) => sum + item["price"],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Canteen App"),
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: menu.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    title: Text(menu[index]["name"]),
                    subtitle: Text("₹${menu[index]["price"]}"),
                    trailing: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          cart.add(menu[index]);
                        });
                      },
                      child: const Text("Add"),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.orange.shade100,
            child: Column(
              children: [
                Text(
                  "Items: ${cart.length}",
                  style: const TextStyle(fontSize: 18),
                ),
                Text(
                  "Total: ₹$total",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Order Placed Successfully")),
                    );
                    setState(() {
                      cart.clear();
                    });
                  },
                  child: const Text("Place Order"),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}