import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class PricingPlan {
  final String title;
  final String subtitle;
  final String price;
  final String tag;
  bool selected;

  PricingPlan({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.tag,
    this.selected = false,
  });
}

class SelectPlanWidget extends StatefulWidget {
  @override
  _SelectPlanWidgetState createState() => _SelectPlanWidgetState();
}

class _SelectPlanWidgetState extends State<SelectPlanWidget> {
  final List<PricingPlan> plans = [
    PricingPlan(
      title: "Weekly Access",
      subtitle: "POPULAR",
      price: "\$100 per Week",
      tag: "SAVE 80%",
      selected: true,
    ),
    PricingPlan(
      title: "Monthly Access",
      subtitle: "BEST VALUE",
      price: "\$1000 per Week",
      tag: "",
    ),
    PricingPlan(
      title: "6 - Month Access",
      subtitle: "RECOMMENDED",
      price: "\$10,000 per Week",
      tag: "",
    ),
  ];

  void _selectPlan(int index) {
    setState(() {
      for (int i = 0; i < plans.length; i++) {
        plans[i].selected = i == index;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Select a plan",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        ...plans.asMap().entries.map(
              (entry) => _buildPlanCard(context, entry.value, entry.key),
            ),
      ],
    );
  }

  Widget _buildPlanCard(BuildContext context, PricingPlan plan, int index) {
    final isSelected = plan.selected;

    return GestureDetector(
      onTap: () => _selectPlan(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.red : Colors.white.withOpacity(0.4),
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_off,
              color: isSelected ? Colors.red : Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        plan.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (plan.tag.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            plan.tag,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.6),
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              plan.price,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }
}



class TopFeaturesCard extends StatelessWidget {
  const TopFeaturesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Top Features",
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.pink.shade200, width: 1.2),
          ),
          child: Column(
            children: const [
              FeatureTile(text: "Unlimited Likes"),
              FeatureTile(text: "Control your Profile"),
              FeatureTile(text: "Control who sees you"),
              FeatureTile(text: "Control who you see"),
              FeatureTile(text: "See who likes you"),
              FeatureTile(
                text: "3 Blind Date per month",
                subText: "Take a chance on love with our blind date feature.",
              ),
              FeatureTile(
                text: "Exclusive Access to the Room",
                subText: "Stay updated on exciting and trending topics",
              ),
              FeatureTile(text: "Hide Ads"),
            ],
          ),
        ),
      ],
    );
  }
}

class FeatureTile extends StatelessWidget {
  final String text;
  final String? subText;

  const FeatureTile({
    Key? key,
    required this.text,
    this.subText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment:
            subText == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            color: Colors.pink.shade200,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subText != null)
                  Text(
                    subText!,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

