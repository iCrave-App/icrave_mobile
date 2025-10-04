// Reusable widget for displaying static content like Terms, Safety Tips, Privacy etc.
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StaticInfoPage extends StatelessWidget {
  
  final List<SectionModel> sections;

  const StaticInfoPage({super.key,  required this.sections});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: sections.map((section) => _buildSection(section)).toList(),
        ),
      ),
    );
  }

  Widget _buildSection(SectionModel section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section.title != null) _sectionTitle(section.title!),
        if (section.subtitle != null) _subsectionTitle(section.subtitle!),
        if (section.body != null) _sectionBody(section.body!),
        if (section.bullets != null) _bulletList(section.bullets!),
        SizedBox(height: 8.h),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _subsectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _sectionBody(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 13.sp, color: Colors.black87, height: 1.5),
      ),
    );
  }

  Widget _bulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((e) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("• "),
              Expanded(child: Text(e, style: TextStyle(fontSize: 13.sp))),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class SectionModel {
  final String? title;
  final String? subtitle;
  final String? body;
  final List<String>? bullets;

  SectionModel({this.title, this.subtitle, this.body, this.bullets});
}
