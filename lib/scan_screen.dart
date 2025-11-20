// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_tts/flutter_tts.dart'; // <--- NEW IMPORT
// import 'api.dart';

// class ScanScreen extends StatefulWidget {
//   const ScanScreen({super.key});

//   @override
//   State<ScanScreen> createState() => _ScanScreenState();
// }

// class _ScanScreenState extends State<ScanScreen> {
//   File? _image;
//   bool _busy = false;
//   Map<String, dynamic>? _result;

//   final _picker = ImagePicker();
//   final FlutterTts flutterTts = FlutterTts(); // <--- TTS OBJECT

//   @override
//   void initState() {
//     super.initState();
//     _initTts();
//   }

//   @override
//   void dispose() {
//     flutterTts.stop();
//     super.dispose();
//   }

//   // --- TTS LOGIC ---
//   void _initTts() async {
//     // Attempt Hindi (hi-IN) or English (en-IN). Language support depends on the device.
//     // Hindi/Telugu/Marathi are supported on most modern Android/iOS devices.
//     await flutterTts.setLanguage("hi-IN");
//     await flutterTts.setSpeechRate(0.55); // Slightly slower speech rate
//     await flutterTts.setVolume(1.0);
//   }

//   Future<void> _speak(String text) async {
//     await flutterTts.stop();
//     if (text.isNotEmpty && !text.contains('No advice returned')) {
//       await flutterTts.speak(text);
//     }
//   }
//   // -------------------

//   Future<void> _pick(ImageSource src) async {
//     final x = await _picker.pickImage(source: src, imageQuality: 80, maxWidth: 1200);
//     if (x == null) return;
//     setState(() {
//       _image = File(x.path);
//       _result = null;
//     });
//     // Stop any speech when new image is picked
//     await flutterTts.stop();
//     await _analyze();
//   }

//   Future<void> _analyze() async {
//     if (_image == null) return;
//     setState(() {
//       _busy = true;
//       _result = null;
//     });
//     try {
//       final bytes = await _image!.readAsBytes();
//       final b64 = base64Encode(bytes);
//       final resp = await analyzeImageBase64(b64);
//       setState(() {
//         _result = resp;
//       });
//     } catch (e) {
//       debugPrint('analyze error: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis failed: ${e.toString()}')));
//     } finally {
//       setState(() {
//         _busy = false;
//       });
//     }
//   }

//   // UI Components ---------------------------------------------------

//   Widget _buildHero() {
//     return Container(
//       height: 320,
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.green.shade50,
//         borderRadius: BorderRadius.circular(20),
//         image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
//       ),
//       child: _image == null
//           ? Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.camera_alt, size: 54, color: Colors.green.shade700),
//                   const SizedBox(height: 8),
//                   const Text('Take a photo of the affected leaf', style: TextStyle(fontSize: 16))
//                 ],
//               ))
//           : null,
//     );
//   }

//   Widget _buildButtons() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Row(children: [
//         Expanded(child: ElevatedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.camera),
//           icon: const Icon(Icons.camera),
//           label: const Text('Camera'),
//         )),
//         const SizedBox(width: 12),
//         Expanded(child: OutlinedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.gallery),
//           icon: const Icon(Icons.photo_library),
//           label: const Text('Gallery'),
//         )),
//       ]),
//     );
//   }

//   Widget _buildResultCard() {
//     if (_result == null) return const SizedBox.shrink();

//     // ---------------------------------------------------------------------
//     // Displaying API Parsing Failures
//     // ---------------------------------------------------------------------
//     if (_result!.containsKey('raw_response')) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         child: Card(
//           color: Colors.red.shade50,
//           elevation: 4,
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               const Text('AI Parsing Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
//               const SizedBox(height: 8),
//               const Text('The AI did not return clean JSON. Check the raw output for extra text/markdown.', style: TextStyle(height: 1.3)),
//               const Divider(),
//               const Text('Raw Response:', style: TextStyle(fontWeight: FontWeight.w600)),
//               Text(_result!['raw_response'].toString(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
//             ]),
//           ),
//         ),
//       );
//     }
//     // ---------------------------------------------------------------------

//     // Assuming clean JSON structure now:
//     final preds = (_result!['predictions'] as List<dynamic>?) ?? [];
//     final advice = _result!['advice'] ?? 'No advice returned from AI model.';

//     if (preds.isEmpty) {
//       return const Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Text("Analysis inconclusive. Please try a clearer image.", style: TextStyle(color: Colors.orange)),
//       );
//     }

//     final prediction = preds.first;
//     final confidence = (prediction['confidence'] ?? 0.0) as double;
//     final overallConfidence = (_result!['overall_confidence'] ?? 0.0) as double;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Card(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         elevation: 4,
//         child: Padding(
//           padding: const EdgeInsets.all(14.0),
//           child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             const Text('AI Diagnosis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const Divider(),

//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               leading: Icon(Icons.bug_report, color: Colors.red.shade700),
//               title: Text(prediction['label'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
//               subtitle: Text('Severity: ${prediction['severity'] ?? 'unknown'}'),
//               trailing: Text('${(confidence * 100).toStringAsFixed(0)}% Certainty', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
//             ),

//             const Divider(),
//             // TTS Integration Here
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Recommended Action', style: TextStyle(fontWeight: FontWeight.w600)),
//                 IconButton(
//                   icon: Icon(Icons.volume_up, color: Colors.green.shade700),
//                   onPressed: () => _speak(advice), // <--- TTS TRIGGER
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(advice, style: const TextStyle(height: 1.35)),
//             const SizedBox(height: 8),

//             Text('Overall Model Confidence: ${(overallConfidence * 100).toStringAsFixed(0)}%',
//               style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
//           ]),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('FarmerSetu — Plant Scan'),
//         backgroundColor: Colors.green.shade700,
//         foregroundColor: Colors.white,
//       ),
//       body: SafeArea(
//         child: Column(children: [
//           _buildHero(),
//           const SizedBox(height: 6),
//           _buildButtons(),
//           if (_busy) const LinearProgressIndicator(color: Colors.green),
//           const SizedBox(height: 8),
//           Expanded(child: SingleChildScrollView(child: _buildResultCard())),
//         ]),
//       ),
//     );
//   }
// }
// lib/scan_screen.dart
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:farmersetu/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'api.dart';
// import 'main.dart';

// class ScanScreen extends StatefulWidget {
//   const ScanScreen({super.key});

//   @override
//   State<ScanScreen> createState() => _ScanScreenState();
// }

// class _ScanScreenState extends State<ScanScreen> {
//   File? _image;
//   bool _busy = false;
//   Map<String, dynamic>? _result;

//   final _picker = ImagePicker();
//   final FlutterTts flutterTts = FlutterTts();

//   // Access the current locale from the static state handler
//   Locale get _currentLocale => MyApp.currentLocale;

//   @override
//   void initState() {
//     super.initState();
//     _initTts();
//   }

//   @override
//   void dispose() {
//     flutterTts.stop();
//     super.dispose();
//   }

//   // --- TTS LOGIC ---
//   void _initTts() async {
//     // Set TTS language based on the current app locale tag (e.g., 'en-IN', 'hi-IN')
//     await flutterTts.setLanguage(_currentLocale.toLanguageTag());
//     await flutterTts.setSpeechRate(0.55);
//     await flutterTts.setVolume(1.0);
//   }

//   Future<void> _speak(String text) async {
//     await flutterTts.stop();
//     if (text.isNotEmpty && !text.contains('No advice returned')) {
//       await flutterTts.speak(text);
//     }
//   }
//   // -------------------

//   Future<void> _pick(ImageSource src) async {
//     final x = await _picker.pickImage(source: src, imageQuality: 80, maxWidth: 1200);
//     if (x == null) return;
//     setState(() {
//       _image = File(x.path);
//       _result = null;
//     });
//     await flutterTts.stop();
//     await _analyze();
//   }

//   Future<void> _analyze() async {
//     if (_image == null) return;
//     setState(() {
//       _busy = true;
//       _result = null;
//     });
//     try {
//       final bytes = await _image!.readAsBytes();
//       final b64 = base64Encode(bytes);

//       // ⭐ API CALL: Pass the language code (e.g., 'en', 'hi')
//       final resp = await analyzeImageBase64(b64, _currentLocale.languageCode);

//       setState(() {
//         _result = resp;
//       });
//     } catch (e) {
//       debugPrint('analyze error: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis failed: ${e.toString()}')));
//     } finally {
//       setState(() {
//         _busy = false;
//       });
//     }
//   }

//   // --- UI Builder Methods ---

//   Widget _buildHero(AppLocalizations loc) {
//     return Container(
//       height: 320,
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.green.shade50,
//         borderRadius: BorderRadius.circular(20),
//         image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
//       ),
//       child: _image == null
//           ? Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.camera_alt, size: 54, color: Colors.green.shade700),
//                   const SizedBox(height: 8),
//                   Text(loc.actionPrompt, style: const TextStyle(fontSize: 16)) // Localized
//                 ],
//               ))
//           : null,
//     );
//   }

//   Widget _buildButtons(AppLocalizations loc) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Row(children: [
//         Expanded(child: ElevatedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.camera),
//           icon: const Icon(Icons.camera),
//           label: Text(loc.camera), // Localized
//         )),
//         const SizedBox(width: 12),
//         Expanded(child: OutlinedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.gallery),
//           icon: const Icon(Icons.photo_library),
//           label: Text(loc.gallery), // Localized
//         )),
//       ]),
//     );
//   }

//   Widget _buildResultCard(AppLocalizations loc) {
//     if (_result == null) return const SizedBox.shrink();

//     if (_result!.containsKey('raw_response')) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         child: Card(
//           color: Colors.red.shade50,
//           elevation: 4,
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               const Text('AI Parsing Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
//               const SizedBox(height: 8),
//               const Text('The AI did not return clean JSON. Check the raw output for extra text/markdown.', style: TextStyle(height: 1.3)),
//               const Divider(),
//               const Text('Raw Response:', style: TextStyle(fontWeight: FontWeight.w600)),
//               Text(_result!['raw_response'].toString(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
//             ]),
//           ),
//         ),
//       );
//     }

//     final preds = (_result!['predictions'] as List<dynamic>?) ?? [];
//     final advice = _result!['advice'] ?? 'No advice returned from AI model.';

//     if (preds.isEmpty) {
//       return const Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Text("Analysis inconclusive. Please try a clearer image.", style: TextStyle(color: Colors.orange)),
//       );
//     }

//     final prediction = preds.first;
//     final confidence = (prediction['confidence'] ?? 0.0) as double;
//     final overallConfidence = (_result!['overall_confidence'] ?? 0.0) as double;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Card(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         elevation: 4,
//         child: Padding(
//           padding: const EdgeInsets.all(14.0),
//           child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text(loc.analysisDiagnosis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), // Localized
//             const Divider(),

//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               leading: Icon(Icons.bug_report, color: Colors.red.shade700),
//               title: Text(prediction['label'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
//               subtitle: Text('Severity: ${prediction['severity'] ?? 'unknown'}'),
//               trailing: Text('${(confidence * 100).toStringAsFixed(0)}% Certainty', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
//             ),

//             const Divider(),
//             // TTS Integration Here
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(loc.recommendedAction, style: const TextStyle(fontWeight: FontWeight.w600)), // Localized
//                 IconButton(
//                   icon: Icon(Icons.volume_up, color: Colors.green.shade700),
//                   onPressed: () => _speak(advice), // TTS TRIGGER
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(advice, style: const TextStyle(height: 1.35)),
//             const SizedBox(height: 8),

//             Text('Overall Model Confidence: ${(overallConfidence * 100).toStringAsFixed(0)}%',
//               style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
//           ]),
//         ),
//       ),
//     );
//   }

//   // NEW: Language Selector Dropdown widget
//   Widget _buildLanguageSelector() {
//     return DropdownButton<String>(
//       value: _currentLocale.languageCode,
//       icon: const Icon(Icons.language, color: Colors.white),
//       underline: const SizedBox.shrink(),
//       items: const [
//         DropdownMenuItem(value: 'en', child: Text('English')),
//         DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
//         DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
//       ],
//       onChanged: (String? newCode) {
//         if (newCode != null) {
//           // Trigger the static state change in main.dart
//           MyApp.setLocale(Locale(newCode));
//         }
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final loc = AppLocalizations.of(context)!;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(loc.appName), // Localized App Title
//         backgroundColor: Colors.green.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           _buildLanguageSelector(), // Language selector in the AppBar
//         ],
//       ),
//       body: SafeArea(
//         child: Column(children: [
//           _buildHero(loc),
//           const SizedBox(height: 6),
//           _buildButtons(loc),
//           if (_busy) const LinearProgressIndicator(color: Colors.green),
//           const SizedBox(height: 8),
//           Expanded(child: SingleChildScrollView(child: _buildResultCard(loc))),
//         ]),
//       ),
//     );
//   }
// }
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:farmersetu/l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// // import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'api.dart';
// import 'main.dart';

// class ScanScreen extends StatefulWidget {
//   const ScanScreen({super.key});

//   @override
//   State<ScanScreen> createState() => _ScanScreenState();
// }

// class _ScanScreenState extends State<ScanScreen> {
//   File? _image;
//   bool _busy = false;
//   Map<String, dynamic>? _result;

//   final _picker = ImagePicker();
//   final FlutterTts flutterTts = FlutterTts();

//   // Access the current locale from the static state handler
//   Locale get _currentLocale => MyApp.currentLocale;

//   @override
//   void initState() {
//     super.initState();
//     _initTts();
//   }

//   @override
//   void dispose() {
//     flutterTts.stop();
//     super.dispose();
//   }

//   // --- TTS LOGIC ---
//   void _initTts() async {
//     // Set TTS language based on the current app locale tag (e.g., 'en-IN', 'hi-IN')
//     // We use .toLanguageTag() which might include region code if specified in main.dart
//     await flutterTts.setLanguage(_currentLocale.toLanguageTag());
//     await flutterTts.setSpeechRate(0.55);
//     await flutterTts.setVolume(1.0);
//   }

//   Future<void> _speak(String text) async {
//     await flutterTts.stop();
//     if (text.isNotEmpty && !text.contains('No advice returned')) {
//       await flutterTts.speak(text);
//     }
//   }
//   // -------------------

//   Future<void> _pick(ImageSource src) async {
//     final x = await _picker.pickImage(source: src, imageQuality: 80, maxWidth: 1200);
//     if (x == null) return;
//     setState(() {
//       _image = File(x.path);
//       _result = null;
//     });
//     await flutterTts.stop();
//     await _analyze();
//   }

//   Future<void> _analyze() async {
//     if (_image == null) return;
//     setState(() {
//       _busy = true;
//       _result = null;
//     });
//     try {
//       final bytes = await _image!.readAsBytes();
//       final b64 = base64Encode(bytes);

//       // ⭐ API CALL: Pass the language code (e.g., 'en', 'hi')
//       final resp = await analyzeImageBase64(b64, _currentLocale.languageCode);

//       setState(() {
//         _result = resp;
//       });

//       // Re-initialize TTS to ensure correct language voice is loaded for the next time
//       _initTts();

//     } catch (e) {
//       debugPrint('analyze error: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis failed: ${e.toString()}')));
//     } finally {
//       setState(() {
//         _busy = false;
//       });
//     }
//   }

//   // --- UI Builder Methods ---

//   Widget _buildHero(AppLocalizations loc) {
//     return Container(
//       height: 320,
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.green.shade50,
//         borderRadius: BorderRadius.circular(20),
//         image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
//       ),
//       child: _image == null
//           ? Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.camera_alt, size: 54, color: Colors.green.shade700),
//                   const SizedBox(height: 8),
//                   Text(loc.actionPrompt, style: const TextStyle(fontSize: 16)) // Localized
//                 ],
//               ))
//           : null,
//     );
//   }

//   Widget _buildButtons(AppLocalizations loc) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Row(children: [
//         Expanded(child: ElevatedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.camera),
//           icon: const Icon(Icons.camera),
//           label: Text(loc.camera), // Localized
//         )),
//         const SizedBox(width: 12),
//         Expanded(child: OutlinedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.gallery),
//           icon: const Icon(Icons.photo_library),
//           label: Text(loc.gallery), // Localized
//         )),
//       ]),
//     );
//   }

//   Widget _buildResultCard(AppLocalizations loc) {
//     if (_result == null) return const SizedBox.shrink();

//     if (_result!.containsKey('raw_response')) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         child: Card(
//           color: Colors.red.shade50,
//           elevation: 4,
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               const Text('AI Parsing Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
//               const SizedBox(height: 8),
//               const Text('The AI did not return clean JSON. Check the raw output for extra text/markdown.', style: TextStyle(height: 1.3)),
//               const Divider(),
//               const Text('Raw Response:', style: TextStyle(fontWeight: FontWeight.w600)),
//               Text(_result!['raw_response'].toString(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
//             ]),
//           ),
//         ),
//       );
//     }

//     final preds = (_result!['predictions'] as List<dynamic>?) ?? [];
//     final advice = _result!['advice'] ?? 'No advice returned from AI model.';

//     if (preds.isEmpty) {
//       return const Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Text("Analysis inconclusive. Please try a clearer image.", style: TextStyle(color: Colors.orange)),
//       );
//     }

//     final prediction = preds.first;
//     final confidence = (prediction['confidence'] ?? 0.0) as double;
//     final overallConfidence = (_result!['overall_confidence'] ?? 0.0) as double;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Card(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         elevation: 4,
//         child: Padding(
//           padding: const EdgeInsets.all(14.0),
//           child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text(loc.analysisDiagnosis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), // Localized
//             const Divider(),

//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               leading: Icon(Icons.bug_report, color: Colors.red.shade700),
//               title: Text(prediction['label'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
//               subtitle: Text('Severity: ${prediction['severity'] ?? 'unknown'}'),
//               trailing: Text('${(confidence * 100).toStringAsFixed(0)}% Certainty', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
//             ),

//             const Divider(),
//             // TTS Integration Here
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(loc.recommendedAction, style: const TextStyle(fontWeight: FontWeight.w600)), // Localized
//                 IconButton(
//                   icon: Icon(Icons.volume_up, color: Colors.green.shade700),
//                   onPressed: () => _speak(advice), // TTS TRIGGER
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(advice, style: const TextStyle(height: 1.35)),
//             const SizedBox(height: 8),

//             Text('Overall Model Confidence: ${(overallConfidence * 100).toStringAsFixed(0)}%',
//               style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
//           ]),
//         ),
//       ),
//     );
//   }

//   // NEW: Language Selector Dropdown widget
//   Widget _buildLanguageSelector() {
//     return DropdownButton<String>(
//       value: _currentLocale.languageCode,
//       icon: const Icon(Icons.language, color: Colors.white),
//       underline: const SizedBox.shrink(),
//       items: const [
//         DropdownMenuItem(value: 'en', child: Text('English')),
//         DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
//         DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
//       ],
//       onChanged: (String? newCode) {
//         if (newCode != null) {
//           // Trigger the static state change in main.dart
//           MyApp.setLocale(Locale(newCode));
//         }
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final loc = AppLocalizations.of(context)!;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(loc.appName), // Localized App Title
//         backgroundColor: Colors.green.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           _buildLanguageSelector(), // Language selector in the AppBar
//         ],
//       ),
//       body: SafeArea(
//         child: Column(children: [
//           _buildHero(loc),
//           const SizedBox(height: 6),
//           _buildButtons(loc),
//           if (_busy) const LinearProgressIndicator(color: Colors.green),
//           const SizedBox(height: 8),
//           Expanded(child: SingleChildScrollView(child: _buildResultCard(loc))),
//         ]),
//       ),
//     );
//   }
// }
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// // 🔥 CORRECT: Use the generated package path
// import 'package:farmersetu/l10n/app_localizations.dart';

// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'api.dart';
// import 'main.dart';

// class ScanScreen extends StatefulWidget {
//   const ScanScreen({super.key});

//   @override
//   State<ScanScreen> createState() => _ScanScreenState();
// }

// class _ScanScreenState extends State<ScanScreen> {
//   File? _image;
//   bool _busy = false;
//   Map<String, dynamic>? _result;

//   final _picker = ImagePicker();
//   final FlutterTts flutterTts = FlutterTts();

//   // Access the current locale from the static state handler
//   Locale get _currentLocale => MyApp.currentLocale;

//   @override
//   void initState() {
//     super.initState();
//     // Initialize TTS when the screen is created
//     _initTts();
//   }

//   @override
//   void dispose() {
//     flutterTts.stop();
//     super.dispose();
//   }

//   // --- TTS LOGIC ---
//   void _initTts() async {
//     // Set TTS language using the full locale tag (e.g., 'en-US', 'hi-IN').
//     // This is called initially AND after a language change.
//     await flutterTts.setLanguage(_currentLocale.toLanguageTag());
//     await flutterTts.setSpeechRate(0.55);
//     await flutterTts.setVolume(1.0);
//   }

//   Future<void> _speak(String text) async {
//     await flutterTts.stop();
//     if (text.isNotEmpty && !text.contains('No advice returned')) {
//       await flutterTts.speak(text);
//     }
//   }
//   // -------------------

//   Future<void> _pick(ImageSource src) async {
//     final x = await _picker.pickImage(source: src, imageQuality: 80, maxWidth: 1200);
//     if (x == null) return;
//     setState(() {
//       _image = File(x.path);
//       _result = null;
//     });
//     await flutterTts.stop();
//     await _analyze();
//   }

//   Future<void> _analyze() async {
//     if (_image == null) return;
//     setState(() {
//       _busy = true;
//       _result = null;
//     });
//     try {
//       final bytes = await _image!.readAsBytes();
//       final b64 = base64Encode(bytes);

//       // API CALL: Pass the language code (e.g., 'en', 'hi')
//       final resp = await analyzeImageBase64(b64, _currentLocale.languageCode);

//       setState(() {
//         _result = resp;
//       });

//       // Re-initialize TTS after analysis completes (in case user changed language while analyzing)
//       _initTts();

//     } catch (e) {
//       debugPrint('analyze error: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis failed: ${e.toString()}')));
//     } finally {
//       setState(() {
//         _busy = false;
//       });
//     }
//   }

//   // --- UI Builder Methods ---

//   Widget _buildHero(AppLocalizations loc) {
//     return Container(
//       height: 320,
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.green.shade50,
//         borderRadius: BorderRadius.circular(20),
//         image: _image != null ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover) : null,
//       ),
//       child: _image == null
//           ? Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.camera_alt, size: 54, color: Colors.green.shade700),
//                   const SizedBox(height: 8),
//                   Text(loc.actionPrompt, style: const TextStyle(fontSize: 16)) // Localized
//                 ],
//               ))
//           : null,
//     );
//   }

//   Widget _buildButtons(AppLocalizations loc) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Row(children: [
//         Expanded(child: ElevatedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.camera),
//           icon: const Icon(Icons.camera),
//           label: Text(loc.camera), // Localized
//         )),
//         const SizedBox(width: 12),
//         Expanded(child: OutlinedButton.icon(
//           onPressed: _busy ? null : () => _pick(ImageSource.gallery),
//           icon: const Icon(Icons.photo_library),
//           label: Text(loc.gallery), // Localized
//         )),
//       ]),
//     );
//   }

//   Widget _buildResultCard(AppLocalizations loc) {
//     if (_result == null) return const SizedBox.shrink();

//     if (_result!.containsKey('raw_response')) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         child: Card(
//           color: Colors.red.shade50,
//           elevation: 4,
//           child: Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//               const Text('AI Parsing Error', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
//               const SizedBox(height: 8),
//               const Text('The AI did not return clean JSON. Check the raw output for extra text/markdown.', style: TextStyle(height: 1.3)),
//               const Divider(),
//               const Text('Raw Response:', style: TextStyle(fontWeight: FontWeight.w600)),
//               Text(_result!['raw_response'].toString(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
//             ]),
//           ),
//         ),
//       );
//     }

//     final preds = (_result!['predictions'] as List<dynamic>?) ?? [];
//     final advice = _result!['advice'] ?? 'No advice returned from AI model.';

//     if (preds.isEmpty) {
//       return const Padding(
//         padding: EdgeInsets.all(16.0),
//         child: Text("Analysis inconclusive. Please try a clearer image.", style: TextStyle(color: Colors.orange)),
//       );
//     }

//     final prediction = preds.first;
//     final confidence = (prediction['confidence'] ?? 0.0) as double;
//     final overallConfidence = (_result!['overall_confidence'] ?? 0.0) as double;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0),
//       child: Card(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         elevation: 4,
//         child: Padding(
//           padding: const EdgeInsets.all(14.0),
//           child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text(loc.analysisDiagnosis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), // Localized
//             const Divider(),

//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               leading: Icon(Icons.bug_report, color: Colors.red.shade700),
//               title: Text(prediction['label'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
//               subtitle: Text('Severity: ${prediction['severity'] ?? 'unknown'}'),
//               trailing: Text('${(confidence * 100).toStringAsFixed(0)}% Certainty', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
//             ),

//             const Divider(),
//             // TTS Integration Here
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(loc.recommendedAction, style: const TextStyle(fontWeight: FontWeight.w600)), // Localized
//                 IconButton(
//                   icon: Icon(Icons.volume_up, color: Colors.green.shade700),
//                   onPressed: () => _speak(advice), // TTS TRIGGER
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(advice, style: const TextStyle(height: 1.35)),
//             const SizedBox(height: 8),

//             Text('Overall Model Confidence: ${(overallConfidence * 100).toStringAsFixed(0)}%',
//               style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
//           ]),
//         ),
//       ),
//     );
//   }

//   // NEW: Language Selector Dropdown widget
//   Widget _buildLanguageSelector() {
//     return DropdownButton<String>(
//       value: _currentLocale.languageCode,
//       icon: const Icon(Icons.language, color: Colors.white),
//       underline: const SizedBox.shrink(),
//       items: const [
//         DropdownMenuItem(value: 'en', child: Text('English')),
//         DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
//         DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
//       ],
//       onChanged: (String? newCode) {
//         if (newCode != null) {
//           // Trigger the static state change in main.dart
//           MyApp.setLocale(Locale(newCode));
//         }
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // 🔥 CRITICAL FIX: Explicitly listen to the localization context change.
//     // This forces the widget to rebuild when the MaterialApp's Locale changes.
//     AppLocalizations.of(context);
//     final loc = AppLocalizations.of(context)!;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(loc.appName), // Localized App Title
//         backgroundColor: Colors.green.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           _buildLanguageSelector(), // Language selector in the AppBar
//         ],
//       ),
//       body: SafeArea(
//         child: Column(children: [
//           _buildHero(loc),
//           const SizedBox(height: 6),
//           _buildButtons(loc),
//           if (_busy) const LinearProgressIndicator(color: Colors.green),
//           const SizedBox(height: 8),
//           Expanded(child: SingleChildScrollView(child: _buildResultCard(loc))),
//         ]),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:farmersetu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';
// ✅ Use the generated package path
import 'api.dart';

class ScanScreen extends StatefulWidget {
  // 🔥 NEW: These are properties passed from the parent (MyApp)
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChange; // The callback function

  const ScanScreen({
    super.key,
    required this.currentLocale,
    required this.onLocaleChange,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? _image;
  bool _busy = false;
  Map<String, dynamic>? _result;

  final _picker = ImagePicker();
  final FlutterTts flutterTts = FlutterTts();

  // Access the current locale from the widget property
  Locale get _currentLocale => widget.currentLocale;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  // --- TTS LOGIC ---
  void _initTts() async {
    // Set TTS language based on the current app locale tag (e.g., 'en-IN', 'hi-IN')
    await flutterTts.setLanguage(_currentLocale.toLanguageTag());
    await flutterTts.setSpeechRate(0.55);
    await flutterTts.setVolume(1.0);
  }

  Future<void> _speak(String text) async {
    await flutterTts.stop();
    if (text.isNotEmpty && !text.contains('No advice returned')) {
      await flutterTts.speak(text);
    }
  }
  // -------------------

  Future<void> _pick(ImageSource src) async {
    final x =
        await _picker.pickImage(source: src, imageQuality: 80, maxWidth: 1200);
    if (x == null) return;
    setState(() {
      _image = File(x.path);
      _result = null;
    });
    await flutterTts.stop();
    await _analyze();
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    setState(() {
      _busy = true;
      _result = null;
    });
    try {
      final bytes = await _image!.readAsBytes();
      final b64 = base64Encode(bytes);

      // API CALL: Pass the language code
      final resp = await analyzeImageBase64(b64, _currentLocale.languageCode);

      setState(() {
        _result = resp;
      });

      // Re-initialize TTS after analysis completes
      _initTts();
    } catch (e) {
      debugPrint('analyze error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: ${e.toString()}')));
    } finally {
      setState(() {
        _busy = false;
      });
    }
  }

  // --- UI Builder Methods ---

  Widget _buildHero(AppLocalizations loc) {
    return Container(
      height: 320,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        image: _image != null
            ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover)
            : null,
      ),
      child: _image == null
          ? Center(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.camera_alt, size: 54, color: Colors.green.shade700),
                const SizedBox(height: 8),
                Text(loc.actionPrompt, style: const TextStyle(fontSize: 16))
              ],
            ))
          : null,
    );
  }

  Widget _buildButtons(AppLocalizations loc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(children: [
        Expanded(
            child: ElevatedButton.icon(
          onPressed: _busy ? null : () => _pick(ImageSource.camera),
          icon: const Icon(Icons.camera),
          label: Text(loc.camera),
        )),
        const SizedBox(width: 12),
        Expanded(
            child: OutlinedButton.icon(
          onPressed: _busy ? null : () => _pick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library),
          label: Text(loc.gallery),
        )),
      ]),
    );
  }

  Widget _buildResultCard(AppLocalizations loc) {
    if (_result == null) return const SizedBox.shrink();

    if (_result!.containsKey('raw_response')) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Card(
          color: Colors.red.shade50,
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('AI Parsing Error',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red)),
              const SizedBox(height: 8),
              const Text(
                  'The AI did not return clean JSON. Check the raw output for extra text/markdown.',
                  style: TextStyle(height: 1.3)),
              const Divider(),
              const Text('Raw Response:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Text(_result!['raw_response'].toString(),
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
        ),
      );
    }

    final preds = (_result!['predictions'] as List<dynamic>?) ?? [];
    final advice = _result!['advice'] ?? 'No advice returned from AI model.';

    if (preds.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text("Analysis inconclusive. Please try a clearer image.",
            style: TextStyle(color: Colors.orange)),
      );
    }

    final prediction = preds.first;
    final confidence = (prediction['confidence'] ?? 0.0) as double;
    final overallConfidence = (_result!['overall_confidence'] ?? 0.0) as double;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(loc.analysisDiagnosis,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.bug_report, color: Colors.red.shade700),
              title: Text(prediction['label'].toString(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16)),
              subtitle:
                  Text('Severity: ${prediction['severity'] ?? 'unknown'}'),
              trailing: Text(
                  '${(confidence * 100).toStringAsFixed(0)}% Certainty',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700)),
            ),

            const Divider(),
            // TTS Integration Here
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(loc.recommendedAction,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                IconButton(
                  icon: Icon(Icons.volume_up, color: Colors.green.shade700),
                  onPressed: () => _speak(advice),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(advice, style: const TextStyle(height: 1.35)),
            const SizedBox(height: 8),

            Text(
                'Overall Model Confidence: ${(overallConfidence * 100).toStringAsFixed(0)}%',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  // NEW: Language Selector Dropdown widget
  Widget _buildLanguageSelector() {
    return DropdownButton<String>(
      // Get value from widget property
      value: widget.currentLocale.languageCode,
      icon: const Icon(Icons.language, color: Colors.white),
      underline: const SizedBox.shrink(),
      items: const [
        DropdownMenuItem(value: 'en', child: Text('English')),
        DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
        DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
      ],
      onChanged: (String? newCode) {
        if (newCode != null) {
          // 🔥 FIX: Call the function passed from MyApp!
          widget.onLocaleChange(Locale(newCode));
          _analyze();
          // Re-initialize TTS immediately for the voice to switch
          _initTts();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // We rely on the parent (MyApp) rebuilding the entire ScanScreen
    // when the Locale changes.
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.appName), // Localized App Title
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          _buildLanguageSelector(), // Language selector in the AppBar
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          _buildHero(loc),
          const SizedBox(height: 6),
          _buildButtons(loc),
          if (_busy) const LinearProgressIndicator(color: Colors.green),
          const SizedBox(height: 8),
          Expanded(child: SingleChildScrollView(child: _buildResultCard(loc))),
        ]),
      ),
    );
  }
}
