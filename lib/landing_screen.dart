import 'package:farmersetu/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'scan_screen.dart';

// Define the URLs for the landing page images
const String _FARMER_HERO_URL =
    "https://imgk.timesnownews.com/media/happy_farmer_istock.jpg"; // Farmer on field

const String _DIAGNOSIS_URL =
    "https://img.freepik.com/premium-photo/farmer39s-hand-embracing-modern-agriculture-scanning-plant-disease-with-smartphone-data-analytics_38013-20495.jpg"; // Leaf inspection

const String _LANGUAGE_URL =
    "https://cdn.dribbble.com/userupload/17759401/file/original-190eb66b1e26eee144540e224a7cae31.png?resize=400x300"; // Mobile phone display

const String _ADVICE_URL =
    "https://img.freepik.com/premium-photo/hands-holding-green-plant-with-soil-nature-background_49280-620.jpg"; // Hand holding sprout

// LandingScreen now receives properties from the parent (MyApp)
class LandingScreen extends StatelessWidget {
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChange;

  const LandingScreen({
    super.key,
    required this.currentLocale,
    required this.onLocaleChange,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(loc.appName,
                  style: const TextStyle(color: Colors.white, fontSize: 20)),
              background: Image.network(
                _FARMER_HERO_URL, // Online Image
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                      color: Colors.green.shade700,
                      alignment: Alignment.center,
                      child:
                          const CircularProgressIndicator(color: Colors.white));
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.green.shade700,
                  alignment: Alignment.center,
                  child:
                      const Icon(Icons.grass, size: 80, color: Colors.white70),
                ),
              ),
            ),
            backgroundColor: Colors.green.shade700,
          ),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.welcomeTitle,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        loc.welcomeSubtitle,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 30),

                      // --- Feature 1: Instant Diagnosis ---
                      _buildFeatureCard(
                        context,
                        title: loc.featureDiagnosisTitle,
                        description: loc.featureDiagnosisDesc,
                        imageUrl: _DIAGNOSIS_URL, // Online Image
                      ),
                      const SizedBox(height: 20),

                      // --- Feature 2: Multilingual Support ---
                      _buildFeatureCard(
                        context,
                        title: loc.featureLanguageTitle,
                        description: loc.featureLanguageDesc,
                        imageUrl: _LANGUAGE_URL, // Online Image
                      ),
                      const SizedBox(height: 20),

                      // --- Feature 3: Actionable Advice ---
                      _buildFeatureCard(
                        context,
                        title: loc.featureAdviceTitle,
                        description: loc.featureAdviceDesc,
                        imageUrl: _ADVICE_URL, // Online Image
                      ),
                      const SizedBox(height: 40),

                      // --- Get Started Button ---
                      Center(
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Navigate and pass the required properties/callbacks
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => ScanScreen(
                                    currentLocale: currentLocale,
                                    onLocaleChange: onLocaleChange,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.arrow_forward),
                            label: Text(loc.getStartedButton),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget uses Image.network
  Widget _buildFeatureCard(BuildContext context,
      {required String title,
      required String description,
      required String imageUrl}) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.center,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                        height: 150,
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                      height: 150,
                      color: Colors.red.shade100,
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image)),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
