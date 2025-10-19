import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddVocabPage extends StatefulWidget {
  @override
  _AddVocabPageState createState() => _AddVocabPageState();
}

class _AddVocabPageState extends State<AddVocabPage> {
  final TextEditingController wordController = TextEditingController();
  final TextEditingController translationsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'add_vocab'.tr(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        ),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: wordController,
              decoration: InputDecoration(
                hintText: "type_vocab".tr(),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: translationsController,
              decoration: InputDecoration(
                hintText: "translation_seperate_with_comma".tr(),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.blueAccent),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                ),
                onPressed: () async {
                  String word = wordController.text.trim();
                  String translations = translationsController.text.trim();
                  if (word.isNotEmpty && translations.isNotEmpty) {
                    Navigator.pop(
                        context, {'word': word, 'translations': translations});

                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();

                    int questDayCounter = prefs.getInt('questDayCounter') ?? 0;
                    int changedQuestDayCounter =prefs.getInt('changedQuestDayCounter') ?? 0;

                    // Tag vergangen?
                    if (questDayCounter > changedQuestDayCounter) {
                      prefs.setInt('newVocabsToday', 1);
                    } else {
                      int newVocabsToday = prefs.getInt('newVocabsToday') ?? 1;
                      prefs.setInt('newVocabsToday', newVocabsToday + 1);
                    }
                    int newVocabsToday = prefs.getInt('newVocabsToday') ?? 1;
                    print('-_-_-_ Vokabeln heute: $newVocabsToday');
                  }
                },
                child: Text("add".tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
