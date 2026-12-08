import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'services/artic_service.dart';
import 'ui/hub_screen.dart';
import 'viewmodels/gallery_vm.dart';
import 'theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        Provider<ArticService>(
          create: (localContext) => ArticService(localContext.read<http.Client>()),
        ),
        ChangeNotifierProvider<GalleryVM>(
          create: (localContext) => GalleryVM(localContext.read<ArticService>()),
        ),
      ],
      child: MaterialApp(
        title: 'Museum',
        debugShowCheckedModeBanner: false,
        //showSemanticsDebugger: true,
        theme: buildTheme(),
        home: const HubScreen(),
      ),
    );
  }
}
