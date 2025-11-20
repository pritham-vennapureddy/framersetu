
// import 'dart:convert';
// import 'package:http/http.dart' as http;

// // ⚠️ IMPORTANT: Replace with your actual Gemini API Key
// const String API_KEY = "AIzaSyAedzYJGYL5ZmXtmtmbwRhf7ptlJpWLC_w";

// // CHECK: Ensure there is NO whitespace before or after these quotes.
// const String GEMINI_ENDPOINT =
//     "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent";

// /// Analyzes a Base64 encoded image using the Gemini API and returns the parsed JSON response.
// Future<Map<String, dynamic>> analyzeImageBase64(String base64Image) async {
//   final String expertPrompt = """
// You are a plant disease expert. 
// Analyze the leaf image and return JSON ONLY. Use the exact JSON structure provided:

// {
//   "predictions": [
//     { "label": "<disease-or-healthy>", "confidence": 0.0-1.0, "severity": "low|moderate|high" }
//   ],
//   "advice": "<short farmer-friendly steps>",
//   "overall_confidence": 0.0-1.0
// }

// STRICTLY return JSON ONLY. DO NOT include any text, preambles, or markdown wrappers (```json) outside of the JSON object.
// """;

//   final body = {
//     "contents": [
//       {
//         "parts": [
//           { "text": expertPrompt },
//           {
//             "inline_data": {
//               "mime_type": "image/jpeg",
//               "data": base64Image,
//             }
//           }
//         ]
//       }
//     ]
//   };

//   // 🔥 CRITICAL FIX: Use .trim() on the URL string to prevent FormatException
//   final String url = "$GEMINI_ENDPOINT?key=$API_KEY";
  
//   final response = await http.post(
//     Uri.parse(url.trim()), 
//     headers: {
//       "Content-Type": "application/json",
//     },
//     body: jsonEncode(body),
//   );

//   if (response.statusCode != 200) {
//     throw Exception(
//       "Gemini API Error ${response.statusCode}: ${response.body}",
//     );
//   }

//   final result = jsonDecode(response.body);
//   final textResponse =
//       result["candidates"][0]["content"]["parts"][0]["text"].trim();

//   // Robust JSON Parsing Logic
//   String cleanedText = textResponse;
  
//   if (cleanedText.startsWith('```json')) {
//     cleanedText = cleanedText.substring('```json'.length);
//   } else if (cleanedText.startsWith('```')) {
//     cleanedText = cleanedText.substring('```'.length);
//   }
//   if (cleanedText.endsWith('```')) {
//     cleanedText = cleanedText.substring(0, cleanedText.length - '```'.length);
//   }
//   cleanedText = cleanedText.trim(); 

//   try {
//     return jsonDecode(cleanedText);
//   } catch (e) {
//     return {
//       "raw_response": textResponse,
//       "parsing_error": "Failed to decode JSON after cleanup.",
//     };
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;

// ⚠️ IMPORTANT: Replace with your actual Gemini API Key
const String API_KEY = "AIzaSyAedzYJGYL5ZmXtmtmbwRhf7ptlJpWLC_w";

const String GEMINI_ENDPOINT =
    "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent";

// ⭐ MODIFIED: Function now accepts the language code
Future<Map<String, dynamic>> analyzeImageBase64(String base64Image, String languageCode) async {
  
  // Map the short code to a name the AI understands
  final String languageName = switch (languageCode) {
    'hi' => 'Hindi',
    'te' => 'Telugu',
    _ => 'English',
  };

  // Inject the language constraint directly into the prompt
  final String expertPrompt = """
You are a plant disease expert. 
Analyze the leaf image and return JSON ONLY. Your entire response MUST be generated in the $languageName language. Use the exact JSON structure provided:

{
  "predictions": [
    { "label": "<disease-or-healthy>", "confidence": 0.0-1.0, "severity": "low|moderate|high" }
  ],
  "advice": "<short farmer-friendly steps in $languageName>",
  "overall_confidence": 0.0-1.0
}

STRICTLY return JSON ONLY. DO NOT include any text, preambles, or markdown wrappers.
""";

  final body = {
    "contents": [
      {
        "parts": [
          { "text": expertPrompt },
          {
            "inline_data": {
              "mime_type": "image/jpeg",
              "data": base64Image,
            }
          }
        ]
      }
    ]
  };

  final String url = "$GEMINI_ENDPOINT?key=$API_KEY";
  
  final response = await http.post(
    Uri.parse(url.trim()), 
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode(body),
  );

  if (response.statusCode != 200) {
    throw Exception(
      "Gemini API Error ${response.statusCode}: ${response.body}",
    );
  }

  final result = jsonDecode(response.body);
  final textResponse =
      result["candidates"][0]["content"]["parts"][0]["text"].trim();

  // Robust JSON Parsing Logic
  String cleanedText = textResponse;
  
  if (cleanedText.startsWith('```json')) {
    cleanedText = cleanedText.substring('```json'.length);
  } else if (cleanedText.startsWith('```')) {
    cleanedText = cleanedText.substring('```'.length);
  }
  if (cleanedText.endsWith('```')) {
    cleanedText = cleanedText.substring(0, cleanedText.length - '```'.length);
  }
  cleanedText = cleanedText.trim(); 

  try {
    return jsonDecode(cleanedText);
  } catch (e) {
    return {
      "raw_response": textResponse,
      "parsing_error": "Failed to decode JSON after cleanup.",
    };
  }
}