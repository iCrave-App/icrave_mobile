import 'package:flutter/material.dart';

class CustomSlider extends StatefulWidget {
  @override
  _CustomSliderState createState() => _CustomSliderState();
}

class _CustomSliderState extends State<CustomSlider> {
  double _value = 90; // Start at 90km

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // optional for visual match
      body: Center(
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.red,
            inactiveTrackColor: Colors.black87,
            thumbColor: Colors.white,
            overlayColor: Colors.red.withOpacity(0.2),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
            trackHeight: 6.0,
            showValueIndicator: ShowValueIndicator.always,
            valueIndicatorColor: Colors.red,
            valueIndicatorTextStyle: const TextStyle(color: Colors.white),
          ),
          child: Slider(
            value: _value,
            min: 0,
            max: 100,
            divisions: 100,
            label: "${_value.toInt()} km",
            onChanged: (double newValue) {
              setState(() {
                _value = newValue;
              });
            },
          ),
        ),
      ),
    );
  }
}
