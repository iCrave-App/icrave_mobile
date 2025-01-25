class Question {
  final String id;
  final String question;
   String answer;
  final List<String> options;
  final String category;
  final int weightage;
  final bool isMandatory;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.category,
    required this.weightage,
    required this.isMandatory,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.answer= ""
  });

  // Factory method to create a Question object from JSON
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json["_id"] as String,
      question: json["question"] as String,
      options: List<String>.from(json["options"]),
      category: json["category"] as String,
      weightage: json["weightage"] as int,
      isMandatory: json["isMandatory"] as bool,
      isActive: json["isActive"] as bool,
      createdAt: DateTime.parse(json["createdAt"]),
      updatedAt: DateTime.parse(json["updatedAt"]),
    );
  }

  // Method to convert a Question object to JSON
  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "question": question,
      "options": options,
      "category": category,
      "weightage": weightage,
      "isMandatory": isMandatory,
      "isActive": isActive,
      "answer": answer,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  Question copyWith({
    String? answer,
  }) {
    return Question(
      id: id,
      question: question,
      options: options,
      category: category,
      weightage: weightage,
      isMandatory: isMandatory,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
      answer: answer ?? this.answer,
    );
  }
}
