import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:intl/date_symbol_data_local.dart';

import 'features/fixtures/data/datasources/fixtures_remote_data_source.dart';
import 'features/fixtures/data/repositories/fixtures_repository_impl.dart';
import 'features/fixtures/domain/repositories/fixtures_repository.dart';
import 'features/fixtures/domain/usecases/get_fixture_detail.dart';
import 'features/fixtures/domain/usecases/get_fixtures_by_date.dart';
import 'features/fixtures/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES');
  final FixturesRepository repository = FixturesRepositoryImpl(
    FixturesRemoteDataSource(),
  );
  runApp(
    MyApp(
      getFixturesByDate: GetFixturesByDate(repository),
      getFixtureDetail: GetFixtureDetail(repository),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.getFixturesByDate,
    required this.getFixtureDetail,
  });

  final GetFixturesByDate getFixturesByDate;
  final GetFixtureDetail getFixtureDetail;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF137547),
          surface: const Color(0xFFF5F7F5),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F5),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('en')],
      home: HomePage(
        getFixturesByDate: getFixturesByDate,
        getFixtureDetail: getFixtureDetail,
      ),
    );
  }
}
