import 'package:get/get.dart';

class Question {
  final String id;
  final String question;
  final RxString answer;
  final List<String> options;
  final RxList<String> selectedAnswers; 
  final int maxSelectable;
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
    String? answer,
    List<String>? selectedAnswers,
    this.maxSelectable = 3,
  })  : answer = RxString(answer ?? ""),
        selectedAnswers = (selectedAnswers ?? <String>[]).obs;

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
      answer: json["answer"] as String?,
      selectedAnswers: List<String>.from(json["selectedAnswers"] ?? []),
      maxSelectable: json["maxSelectable"] ?? 3,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "question": question,
      "options": options,
      "category": category,
      "weightage": weightage,
      "isMandatory": isMandatory,
      "isActive": isActive,
      "answer": answer.value,
      "selectedAnswers": selectedAnswers.toList(),
      "maxSelectable": maxSelectable,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }

  Question copyWith({
    String? answer,
    List<String>? selectedAnswers,
    int? maxSelectable,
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
      answer: answer ?? this.answer.value,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers.toList(),
      maxSelectable: maxSelectable ?? this.maxSelectable,
    );
  }
}
