import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Setmaker extends StatefulWidget {
  const Setmaker({super.key});

  @override
  State<Setmaker> createState() => _SetmakerState();
}

class _SetmakerState extends State<Setmaker> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  List<String> sets = [];
  Map<String, int> percentPointsMap = {};

  @override
  void initState() {
    super.initState();
    _loadVocabSets();
  }

  Future<void> _addNewSet() async {
    String setName = _controller.text.trim();
    if (setName.isNotEmpty && !sets.contains(setName)) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      sets.add(setName);
      percentPointsMap[setName] = 0;

      await prefs.setStringList('vocabSets', sets);
      await prefs.setInt('${setName}_level', 0);

      _controller.clear(); // Textfeld leeren
      setState(() {});
    }
  }

  // void _onItemTapped(int index) {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => VocabListPage(setName: sets[index]),
  //     ),
  //   ).then((_) => _loadVocabSets());
  // }

  Future<void> _loadVocabSets() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> storedSets = prefs.getStringList('vocabSets') ?? [];

    Map<String, int> loadedLevels = {};
    for (String set in storedSets) {
      loadedLevels[set] = prefs.getInt('${set}_level') ?? 0;
    }

    setState(() {
      sets = storedSets;
      percentPointsMap = loadedLevels;
    });
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('new_set'.tr(),
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      centerTitle: true,
      foregroundColor: Colors.white
    ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center, // ❗Zentrierung aktiviert
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.06),
           Text(
            "create_new_set".tr(),
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.03),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: "set_name".tr(),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.03),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await _addNewSet();
                setState(() {});
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "add".tr(),
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 20),
      
          // ❗ Zentrierte Liste
          Text(
            "your_sets".tr(),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center, // ❗Text mittig
          ),
          const SizedBox(height: 10),
      
          Expanded(
            child: Center(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: sets.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(
                      sets[index] == "schwierig" ? "personalized".tr() : sets[index],
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    leading: const Icon(Icons.arrow_forward, color: Colors.blue),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}