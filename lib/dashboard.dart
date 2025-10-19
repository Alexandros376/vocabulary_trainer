import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int? total;
  int streak = 0;
  String? lastStudyDate;
  int? xp;
  int? gems;
  int? steps;
  int? totalLearned;

  int? spot1;
  int? spot2;
  int? spot3;
  int? spot4;
  int? spot5;
  int? spot6;
  int? spot7;

  DateTime today = DateTime.now();
  List<String> weekdays = ["MO", "DI", "MI", "DO", "FR", "SA", "SO"];
  int? currentIndex;
  String? currentWeekday;

  Duration? streakReset;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // clearSharedPrefs();
      _loadStats();
      tempStreak();
    });
    checkRating();
  }

  void tempStreak() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int strk = prefs.getInt('gems') ?? 0;
    print("streak: $strk");
  }

  void checkRating() async {
    final prefs = await SharedPreferences.getInstance();

    final lastShown = prefs.getString('lastShown') != null
        ? DateTime.parse(prefs.getString('lastShown')!)
        : DateTime.now().subtract(Duration(days: 6));

    DateTime now = DateTime.now();
    final difference = now.difference(lastShown);

    if (difference < Duration(days: 5)) {
    } else {
      bool hasRated = prefs.getBool('hasRated') ?? false;
      if (!hasRated) {
        showRating(context);
      }
    }
  }

  Future<void> openPlayStore() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('hasRated', true);
    final Uri url =
        Uri.parse("https://play.google.com/store/games?device=windows&pli=1");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Konnte den Play Store nicht öffnen.';
    }
  }

  void showRating(BuildContext context) {
    double userRating = 3;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Wie gefällt dir unsere App?"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RatingBar.builder(
              initialRating: userRating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
              itemBuilder: (context, _) => Icon(
                Icons.star,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                userRating = rating;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              Navigator.pop(context);
              prefs.setString('hasRated', DateTime.now().toIso8601String());
            },
            child: Text("Später"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (userRating >= 4) {
                openPlayStore(); // zur Storeseite
              } else {
                // Optional: Feedback-Dialog oder Snackbar zeigen
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Danke für dein Feedback!")),
                );
              }
            },
            child: Text("Senden"),
          ),
        ],
      ),
    );
  }

  Future<void> clearSharedPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Removes all stored key-value pairs
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();

    // prefs.setInt('chest_boosters', 100);
    currentIndex = today.weekday - 1;
    currentWeekday = weekdays[today.weekday - 1];

    total = prefs.getInt('totalVocabulary') ?? 0;
    streak = prefs.getInt('streak') ?? 0;
    lastStudyDate = prefs.getString('lastStudyDate');
    totalLearned = prefs.getInt('totalLearned') ?? 0;

    spot1 = prefs.getInt('spot1') ?? 0;
    spot2 = prefs.getInt('spot2') ?? 0;
    spot3 = prefs.getInt('spot3') ?? 0;
    spot4 = prefs.getInt('spot4') ?? 0;
    spot5 = prefs.getInt('spot5') ?? 0;
    spot6 = prefs.getInt('spot6') ?? 0;
    spot7 = prefs.getInt('spot7') ?? 0;

    gems = prefs.getInt('gems') ?? 0;
    xp = prefs.getInt('xp') ?? 0;
    steps = prefs.getInt('steps') ?? 0;

    final supabase = Supabase.instance.client;

    Future<void> submitScore(String username, int score) async {
      final response = await supabase.from('scores').upsert({
        'username': username,
        'score': score,
      });

      if (response.error != null) {
        print('Error: ${response.error!.message}');
      } else {
        print('Score successfully submitted!');
      }
    }

    DateTime now = DateTime.now();
    DateTime? lastChecked = await loadCheckDate();

    bool isSameDay(DateTime a, DateTime b) {
      return a.year == b.year && a.month == b.month && a.day == b.day;
    }

    if (lastChecked != null && !isSameDay(lastChecked, now)) {
      int dayDifference = now.difference(lastChecked).inDays;
      print('Tage Unterschied: $dayDifference');

      List<int?> oldSpots = [spot1, spot2, spot3, spot4, spot5, spot6, spot7];
      int shift = dayDifference.clamp(0, 6);
      List<int> newSpots = List.filled(7, 0);

      // Verschiebe die alten Werte
      for (int i = 0; i < 7 - shift; i++) {
        newSpots[i] = oldSpots[i + shift] ?? 0;
      }

      // Berechne neuen Spot7-Wert
      int sumOld = newSpots.sublist(0, 6).fold(0, (a, b) => a + b);
      int calcSpot7 = (totalLearned ?? 0) - sumOld;

      // Werte speichern
      for (int i = 0; i < 6; i++) {
        await prefs.setInt('spot${i + 1}', newSpots[i]);
      }
      await prefs.setInt('spot7', calcSpot7);
      await prefs.setString(
          'lastCheckDate', DateFormat('yyyy-MM-dd').format(now));

      // State aktualisieren
      setState(() {
        spot1 = newSpots[0];
        spot2 = newSpots[1];
        spot3 = newSpots[2];
        spot4 = newSpots[3];
        spot5 = newSpots[4];
        spot6 = newSpots[5];
        spot7 = calcSpot7;
      });
    } else {
      // Kein Tag vergangen oder first-time setup
      int sumOld = (spot1 ?? 0) +
          (spot2 ?? 0) +
          (spot3 ?? 0) +
          (spot4 ?? 0) +
          (spot5 ?? 0) +
          (spot6 ?? 0);
      int calcSpot7 = (totalLearned ?? 0) - sumOld;

      await prefs.setInt('spot7', calcSpot7);
      await prefs.setString(
          'lastCheckDate', DateFormat('yyyy-MM-dd').format(now));

      setState(() {
        spot7 = calcSpot7;
      });
    }

    // --- streak ---
    final lastStreakSet = prefs.getString('lastStreakSet') != null
        ? DateTime.parse(prefs.getString('lastStreakSet')!)
        : DateTime.now().subtract(Duration(days: 2));

    DateTime jetzt = DateTime.now();
    final differenz = jetzt.difference(lastStreakSet);

    if (differenz < Duration(days: 1)) {
    } else {
      prefs.setDouble('streak', 0);
      setState(() {
        streak = 0;
      });
    }
    // --- streak ---

    final Duration seitLetztemStreak = lastStreakSet.difference(jetzt);
    streakReset = Duration(hours: 24) + seitLetztemStreak;
  }

  Future<DateTime?> loadCheckDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('lastCheckDate');
    if (dateStr != null) {
      return DateTime.tryParse(dateStr);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('dashboard'.tr(),
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'stats'.tr(),
                style: GoogleFonts.fredoka(
                    fontSize: 24, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.center,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.6,
                      child: Card(
                        elevation: 2.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildStatRow(
                                  Icons.star,
                                  "xp".tr(),
                                  xp?.toString() ?? "0",
                                  const Color.fromARGB(255, 246, 221, 0)),
                              const Divider(),
                              _buildStatRow(Icons.diamond, "gems".tr(),
                                  gems?.toString() ?? "0", Colors.blue),
                              const Divider(),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 12),
                                child: _buildStatRow(
                                  Icons.local_fire_department,
                                  "Streak".tr(),
                                  streak.toString(),
                                  Colors.deepOrangeAccent,
                                  fontSize: 20,
                                  iconSize: 23,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                      SizedBox(
                        width: 250,

                        child: Text.rich(
                          TextSpan(
                            text: 'Streak resets in: ',
                            style: const TextStyle(fontSize: 18),
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade900.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${(streakReset ?? Duration.zero).inHours}h, ${(streakReset ?? Duration.zero).inMinutes % 60}m, ${(streakReset ?? Duration.zero).inSeconds % 60}s',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                  ],
                ),
                
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.06),
              Text(
                'overview'.tr(),
                style: GoogleFonts.fredoka(
                    fontSize: 24, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.35,
                child: Expanded(
                  child: Card(
                    elevation: 2.5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                        padding: const EdgeInsets.only(
                            top: 16.0, bottom: 16, left: 10, right: 20),
                        child: LineChart(
                          LineChartData(
                            minY: totalLearned == null
                                ? 0
                                : totalLearned! <= -5
                                    ? (totalLearned ?? 0).toDouble()
                                    : 0,
                            maxY: totalLearned == null || totalLearned! <= 5
                                ? (totalLearned ?? 0).toDouble() > 10
                                    ? (totalLearned ?? 0).toDouble() * 1.2
                                    : 5
                                : [
                                    spot1 ?? 0,
                                    spot2 ?? 0,
                                    spot3 ?? 0,
                                    spot4 ?? 0,
                                    spot5 ?? 0,
                                    spot6 ?? 0,
                                    spot7 ?? 0
                                  ].reduce((a, b) => a > b ? a : b).toDouble(),
                            gridData: FlGridData(
                              show: true,
                              drawHorizontalLine: true,
                              drawVerticalLine: false,
                              horizontalInterval:
                                  totalLearned == null || totalLearned! <= 5
                                      ? 1.0
                                      : (totalLearned!.toDouble() / 5),
                              verticalInterval: 1.0,
                              getDrawingHorizontalLine: (value) => FlLine(
                                color: Colors.grey.withOpacity(0.5),
                                strokeWidth: 1,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                    showTitles: true, reservedSize: 40),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 30,
                                  getTitlesWidget: (value, meta) {
                                    List<String> weekdays = [
                                      "MON".tr(),
                                      "TUE".tr(),
                                      "WEN".tr(),
                                      "THU".tr(),
                                      "FRI".tr(),
                                      "SAT".tr(),
                                      "SUN".tr()
                                    ];
                                    DateTime today = DateTime.now();
                                    int currentIndex = today.weekday -
                                        1; // Liefert den Index des aktuellen Tages (0-6)

                                    switch (value.toInt()) {
                                      case 1:
                                        return Text(weekdays[
                                            (currentIndex - 6 + 7) %
                                                7]); // Zyklisch durch die Liste
                                      case 2:
                                        return Text(weekdays[
                                            (currentIndex - 5 + 7) % 7]);
                                      case 3:
                                        return Text(weekdays[
                                            (currentIndex - 4 + 7) % 7]);
                                      case 4:
                                        return Text(weekdays[
                                            (currentIndex - 3 + 7) % 7]);
                                      case 5:
                                        return Text(weekdays[
                                            (currentIndex - 2 + 7) % 7]);
                                      case 6:
                                        return Text(weekdays[
                                            (currentIndex - 1 + 7) % 7]);
                                      case 7:
                                        return Text(weekdays[
                                            currentIndex]); // Aktueller Tag
                                      default:
                                        return Text("");
                                    }
                                  },
                                ),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: [
                                  FlSpot(1, (spot1 ?? 0).toDouble()),
                                  FlSpot(2, (spot2 ?? 0).toDouble()),
                                  FlSpot(3, (spot3 ?? 0).toDouble()),
                                  FlSpot(4, (spot4 ?? 0).toDouble()),
                                  FlSpot(5, (spot5 ?? 0).toDouble()),
                                  FlSpot(6, (spot6 ?? 0).toDouble()),
                                  FlSpot(7, (spot7 ?? 0).toDouble()),
                                ],
                                isCurved: false,
                                color: Colors.blue,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.blue.withOpacity(0.2),
                                ),
                                dotData: FlDotData(show: false),
                              ),
                            ],
                          ),
                        )),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 5.0),
                child: Text(
                  'change_text'.tr(),
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value, Color color,
      {double fontSize = 18, double iconSize = 24}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: iconSize),
          const SizedBox(width: 12),
          Text(label,
              style:
                  TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: fontSize,
                  color: color,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
