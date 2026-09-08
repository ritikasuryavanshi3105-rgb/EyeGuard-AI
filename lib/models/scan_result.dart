/// Severity level enum for Eye Diseases
enum DiseaseSeverity {
  normal,
  mild,
  moderate,
  severe,
}

/// Model representing a verified real eye hospital & specialist department
class HospitalSpecialist {
  final String name;
  final String department;
  final String city;
  final String location;
  final String helpline;
  final String website;
  final String description;

  const HospitalSpecialist({
    required this.name,
    required this.department,
    required this.city,
    required this.location,
    required this.helpline,
    required this.website,
    required this.description,
  });

  factory HospitalSpecialist.fromJson(Map<String, dynamic> json) {
    return HospitalSpecialist(
      name: json['name']?.toString() ?? '',
      department: json['department']?.toString() ?? 'Ophthalmic Department',
      city: json['city']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      helpline: json['helpline']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'department': department,
      'city': city,
      'location': location,
      'helpline': helpline,
      'website': website,
      'description': description,
    };
  }
}

/// Model representing an Eye Scan AI Prediction Result
class ScanResult {
  final String id;
  final String diseaseName;
  final double confidencePercentage;
  final DiseaseSeverity severity;
  final String summary;
  final DateTime scanDate;
  final String imageUrl;
  final String? gradcamImage;
  final Map<String, double>? classProbabilities;
  final List<String> findings;
  final List<String> recommendations;
  final List<String> foodsToEat;
  final List<String> foodsToAvoid;
  final List<String> lifestyleTips;
  final String? conditionOverview;
  final List<String> symptoms;
  final List<String> riskFactors;
  final String? gradcamExplanation;
  final List<String> nextSteps;
  final List<HospitalSpecialist> recommendedSpecialists;

  ScanResult({
    required this.id,
    required this.diseaseName,
    required this.confidencePercentage,
    required this.severity,
    required this.summary,
    required this.scanDate,
    required this.imageUrl,
    this.gradcamImage,
    this.classProbabilities,
    required this.findings,
    required this.recommendations,
    required this.foodsToEat,
    required this.foodsToAvoid,
    required this.lifestyleTips,
    this.conditionOverview,
    this.symptoms = const [],
    this.riskFactors = const [],
    this.gradcamExplanation,
    this.nextSteps = const [],
    this.recommendedSpecialists = const [],
  });

  String get severityLabel {
    switch (severity) {
      case DiseaseSeverity.normal:
        return 'Normal / Low';
      case DiseaseSeverity.mild:
        return 'Mild';
      case DiseaseSeverity.moderate:
        return 'Moderate';
      case DiseaseSeverity.severe:
        return 'High / Severe';
    }
  }

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    // Parse class probabilities map if provided
    Map<String, double>? probs;
    if (json['class_probabilities'] is Map) {
      probs = {};
      (json['class_probabilities'] as Map).forEach((key, value) {
        probs![key.toString()] = (value as num).toDouble();
      });
    }

    // Parse specialists list
    List<HospitalSpecialist> specialists = [];
    if (json['recommended_specialists'] is List) {
      specialists = (json['recommended_specialists'] as List)
          .map((item) => HospitalSpecialist.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    }

    return ScanResult(
      id: json['id']?.toString() ?? 'scan_${DateTime.now().millisecondsSinceEpoch}',
      diseaseName: json['prediction']?.toString() ?? json['disease_name']?.toString() ?? 'Normal',
      confidencePercentage: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      severity: DiseaseSeverity.values.firstWhere(
        (e) => e.name.toLowerCase() == (json['severity']?.toString().toLowerCase() ?? 'normal'),
        orElse: () => DiseaseSeverity.normal,
      ),
      summary: json['summary']?.toString() ?? '',
      scanDate: json['scan_date'] != null
          ? (DateTime.tryParse(json['scan_date'].toString()) ?? DateTime.now())
          : DateTime.now(),
      imageUrl: json['image_url']?.toString() ?? '',
      gradcamImage: json['gradcam_image']?.toString(),
      classProbabilities: probs,
      findings: List<String>.from(
        (json['findings'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      recommendations: List<String>.from(
        (json['recommendations'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      foodsToEat: List<String>.from(
        (json['foods_to_eat'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      foodsToAvoid: List<String>.from(
        (json['foods_to_avoid'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      lifestyleTips: List<String>.from(
        (json['lifestyle_tips'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      conditionOverview: json['condition_overview']?.toString(),
      symptoms: List<String>.from(
        (json['symptoms'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      riskFactors: List<String>.from(
        (json['risk_factors'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      gradcamExplanation: json['gradcam_explanation']?.toString(),
      nextSteps: List<String>.from(
        (json['next_steps'] as List?)?.map((e) => e.toString()) ?? [],
      ),
      recommendedSpecialists: specialists,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'disease_name': diseaseName,
      'prediction': diseaseName,
      'confidence': confidencePercentage,
      'severity': severity.name,
      'summary': summary,
      'scan_date': scanDate.toIso8601String(),
      'image_url': imageUrl,
      'gradcam_image': gradcamImage,
      'class_probabilities': classProbabilities,
      'findings': findings,
      'recommendations': recommendations,
      'foods_to_eat': foodsToEat,
      'foods_to_avoid': foodsToAvoid,
      'lifestyle_tips': lifestyleTips,
      'condition_overview': conditionOverview,
      'symptoms': symptoms,
      'risk_factors': riskFactors,
      'gradcam_explanation': gradcamExplanation,
      'next_steps': nextSteps,
      'recommended_specialists': recommendedSpecialists.map((s) => s.toJson()).toList(),
    };
  }
}
