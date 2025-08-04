import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/api/api_services.dart';
import 'package:restaurant_app/providers/detail/restaurant_detail_provider.dart';
import 'package:restaurant_app/providers/favorite/favorite_app_bar_provider.dart';
import 'package:restaurant_app/providers/home/home_app_bar_provider.dart';
import 'package:restaurant_app/providers/home/restaurant_list_provider.dart';
import 'package:restaurant_app/providers/main/index_nav_provider.dart';
import 'package:restaurant_app/providers/search/restaurant_search_provider.dart';
import 'package:restaurant_app/providers/search/search_app_bar_provider.dart';
import 'package:restaurant_app/providers/services/local_database_provider.dart';
import 'package:restaurant_app/providers/services/notification_provider.dart';
import 'package:restaurant_app/providers/services/shared_preferences_provider.dart';
import 'package:restaurant_app/services/notification_service.dart';
import 'package:restaurant_app/services/shared_preferences_service.dart';
import 'package:restaurant_app/services/sqlite_service.dart';
import 'package:restaurant_app/static/navigation_route.dart';
import 'package:restaurant_app/theme/theme.dart';
import 'package:restaurant_app/theme/util.dart';
import 'package:restaurant_app/ui/screens/detail/detail_screen.dart';
import 'package:restaurant_app/ui/screens/main/main_screen.dart';
import 'package:restaurant_app/ui/screens/search/search_screen.dart';
import 'package:restaurant_app/ui/screens/setting/setting_screen.dart';
import 'package:restaurant_app/ui/screens/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => ApiServices()),
        Provider(create: (_) => SharedPreferencesService(prefs)),
        Provider(create: (_) => SqliteService()),
        Provider(
          create: (_) => NotificationService()
            ..init()
            ..configureLocalTimeZone(),
        ),
        ChangeNotifierProvider(create: (_) => HomeAppBarProvider()),
        ChangeNotifierProvider(create: (_) => SearchAppBarProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteAppBarProvider()),
        ChangeNotifierProvider(create: (_) => IndexNavProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantListProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantDetailProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantSearchProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) => SharedPreferencesProvider(
            context.read<SharedPreferencesService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              LocalDatabaseProvider(context.read<SqliteService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              NotificationProvider(context.read<NotificationService>())
                ..requestPermissions(),
        ),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    /**
     * Using Material Theme builder
     * https://material-foundation.github.io/material-theme-builder/
     * */
    TextTheme textTheme = createTextTheme(context, "Poppins", "Poppins");

    MaterialTheme theme = MaterialTheme(textTheme);

    return Consumer<SharedPreferencesProvider>(
      builder: (context, provider, _) {
        if (provider.isReminderEnabled) {
          context
              .read<NotificationProvider>()
              .scheduleDailyElevenAMNotification();
        } else {
          context.read<NotificationProvider>().cancelNotification();
        }

        return MaterialApp(
          title: 'Restaurant App',
          theme: theme.light(),
          darkTheme: theme.dark(),
          themeMode: provider.isDarkMode == true
              ? ThemeMode.dark
              : ThemeMode.light,
          initialRoute: NavigationRoute.splashRoute.name,
          routes: {
            NavigationRoute.splashRoute.name: (_) => const SplashScreen(),
            NavigationRoute.mainRoute.name: (_) => const MainScreen(),
            NavigationRoute.detailRoute.name: (context) => DetailScreen(
              restaurantId:
                  ModalRoute.of(context)?.settings.arguments as String,
            ),
            NavigationRoute.searchRoute.name: (context) => SearchScreen(
              query: ModalRoute.of(context)?.settings.arguments as String,
            ),
            NavigationRoute.settingRoute.name: (_) => const SettingScreen(),
          },
        );
      },
    );
  }
}
