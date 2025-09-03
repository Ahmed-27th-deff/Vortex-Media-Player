import 'package:flutter/material.dart';

import '../widgets/app_drawer.dart';

class HomeView extends StatelessWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 👇 Now the drawer lives in a separate file
      drawer: const AppDrawer(),

      appBar: AppBar(
        automaticallyImplyLeading: true,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.flash_on, // replace with your app icon
              color: Colors.white,
              size: 28,
            ),
            SizedBox(width: 8),
            Text(
              'Vortex',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
      ),

      body: const Center(
        child: Text('Home Screen'),
      ),
    );
  }
}
