/// Data model holding all user-configured travel parameters.
class TravelPlan {
  final int tripDuration;       // days
  final double budget;          // RM
  final int participants;
  final String destination;
  final String travelType;      // Budget | Mid-Range | Luxury

  const TravelPlan({
    required this.tripDuration,
    required this.budget,
    required this.participants,
    required this.destination,
    required this.travelType,
  });

  /// Builds the image-generation prompt.
  String toImagePrompt() {
    return 'A stunning $travelType travel destination poster of $destination. '
        'Professional travel photography style, vibrant colours, '
        'cinematic lighting, ultra-detailed landscape, tourist hotspots visible. '
        'Text overlay: "$destination" in elegant typography. '
        '4K quality travel magazine cover.';
  }

  /// Builds the Firebase AI (Gemini) prompt for recommendations.
  String toAiPrompt() {
    return '''
You are an expert travel advisor. A user is planning a trip with the following details:

- Destination: $destination
- Trip Duration: $tripDuration days
- Total Budget: RM $budget
- Number of Participants: $participants
- Travel Type: $travelType

Generate personalised travel recommendations in VALID JSON ONLY.
Do NOT include markdown formatting, code blocks, or any text outside the JSON.

Required structure:
{
  "destination": "",
  "trip_summary": "",
  "daily_budget_per_person": 0,
  "accommodation": {
    "type": "",
    "recommendation": "",
    "estimated_cost_per_night": 0
  },
  "top_attractions": [
    { "name": "", "description": "", "entry_fee_rm": 0 }
  ],
  "food_recommendations": [
    { "meal_type": "", "suggestion": "", "estimated_cost_rm": 0 }
  ],
  "transportation": {
    "getting_there": "",
    "local_transport": "",
    "estimated_cost_rm": 0
  },
  "travel_tips": [],
  "packing_essentials": [],
  "best_time_to_visit": ""
}
''';
  }
}
