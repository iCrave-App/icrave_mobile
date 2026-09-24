import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/user_location_service.dart';
import 'package:icrave_mobile/utils/utilities/location_utils.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ChangeLocationSheet extends StatefulWidget {
  const ChangeLocationSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ChangeLocationSheet(),
    );
  }

  @override
  State<ChangeLocationSheet> createState() => _ChangeLocationSheetState();
}

class _ChangeLocationSheetState extends State<ChangeLocationSheet> {
  final TextEditingController _searchController = TextEditingController();
  final UserLocationService _locationService = UserLocationService();

  bool _isSearching = false;
  bool _isUpdating = false;
  List<LocationSearchResult> _searchResults = [];

  // Popular quick-selection destinations
  final List<Map<String, dynamic>> _popularDestinations = [
    {'name': 'Lagos, Nigeria', 'lat': 6.5244, 'lng': 3.3792},
    {'name': 'Abuja, Nigeria', 'lat': 9.0765, 'lng': 7.3986},
    {'name': 'London, UK', 'lat': 51.5074, 'lng': -0.1278},
    {'name': 'New York, USA', 'lat': 40.7128, 'lng': -74.0060},
    {'name': 'Toronto, Canada', 'lat': 43.6532, 'lng': -79.3832},
    {'name': 'Accra, Ghana', 'lat': 5.6037, 'lng': -0.1870},
    {'name': 'Nairobi, Kenya', 'lat': -1.2921, 'lng': 36.8219},
    {'name': 'Atlanta, USA', 'lat': 33.7490, 'lng': -84.3880},
  ];

  String get _currentAddress {
    if (Get.isRegistered<UserData>()) {
      final user = Get.find<UserData>();
      final generic = LocationUtils.toGenericAddress(user.address);
      if (generic.isNotEmpty) return generic;
    }
    return 'Nearby';
  }

  Future<void> _handleGpsLocation() async {
    setState(() {
      _isUpdating = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        showError('Please enable GPS / Location services on your device');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          showError('Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        showError('Location permissions are permanently denied. Please allow in device settings.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String genericAddress = 'Nearby';
      if (placemarks.isNotEmpty) {
        genericAddress = LocationUtils.formatPlacemark(placemarks.first);
      }

      await _locationService.changeLocationManually(
        genericAddress: genericAddress,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (mounted) {
        Navigator.pop(context);
        showSuccess('Location updated to $genericAddress! 📍');
      }
    } catch (e) {
      showError('Failed to get GPS location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _onSearchSubmitted(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchResults.clear();
    });

    try {
      final results = await _locationService.searchLocations(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
        });
        if (results.isEmpty) {
          showError('No matching cities found for "$query"');
        }
      }
    } catch (e) {
      showError('Error searching location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _selectLocation(String genericAddress, double lat, double lng) async {
    setState(() {
      _isUpdating = true;
    });

    try {
      await _locationService.changeLocationManually(
        genericAddress: genericAddress,
        latitude: lat,
        longitude: lng,
      );

      if (mounted) {
        Navigator.pop(context);
        showSuccess('Location set to $genericAddress! Showing cravers nearby 🌍');
      }
    } catch (e) {
      showError('Failed to update location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Header Row
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: CraveColors.dark_red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: PhosphorIcon(
                    PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
                    color: CraveColors.dark_red,
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Change Discovery Location',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Explore potential matches in other cities or spots',
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white60),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Current Location Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Icon(Icons.my_location, size: 16.sp, color: CraveColors.dark_red),
                  SizedBox(width: 8.w),
                  Text(
                    'Current Location: ',
                    style: TextStyle(fontSize: 12.sp, color: Colors.white60),
                  ),
                  Expanded(
                    child: Text(
                      _currentAddress,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),

            // Use GPS Location Button
            GestureDetector(
              onTap: _isUpdating ? null : _handleGpsLocation,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      CraveColors.dark_red.withOpacity(0.2),
                      const Color(0xFFFF2A54).withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: CraveColors.dark_red.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isUpdating)
                      SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else ...[
                      PhosphorIcon(
                        PhosphorIcons.navigationArrow(PhosphorIconsStyle.fill),
                        color: const Color(0xFFFF2A54),
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Use My Current GPS Spot',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 18.h),

            // Search Bar
            Text(
              'Search Any City or Neighborhood',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.white12),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                textInputAction: TextInputAction.search,
                onSubmitted: _onSearchSubmitted,
                decoration: InputDecoration(
                  hintText: 'e.g. Lekki, New York, London, Abuja...',
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 13.sp),
                  prefixIcon: Icon(
                    PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.regular),
                    color: Colors.white54,
                    size: 18.sp,
                  ),
                  suffixIcon: _isSearching
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: Center(
                            child: SizedBox(
                              width: 14.w,
                              height: 14.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        )
                      : IconButton(
                          icon: Icon(
                            PhosphorIcons.arrowRight(PhosphorIconsStyle.bold),
                            color: CraveColors.dark_red,
                            size: 18.sp,
                          ),
                          onPressed: () => _onSearchSubmitted(_searchController.text),
                        ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                ),
              ),
            ),

            // Search Results List
            if (_searchResults.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.white12),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, __) => Divider(color: Colors.white10, height: 1.h),
                  itemBuilder: (context, index) {
                    final item = _searchResults[index];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        PhosphorIcons.mapPin(PhosphorIconsStyle.fill),
                        color: CraveColors.dark_red,
                        size: 16.sp,
                      ),
                      title: Text(
                        item.genericAddress,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white38,
                        size: 12.sp,
                      ),
                      onTap: () => _selectLocation(
                        item.genericAddress,
                        item.latitude,
                        item.longitude,
                      ),
                    );
                  },
                ),
              ),
            ],

            SizedBox(height: 18.h),

            // Popular Destinations Chips
            Text(
              'Popular Destinations',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: _popularDestinations.map((dest) {
                return GestureDetector(
                  onTap: _isUpdating
                      ? null
                      : () => _selectLocation(
                            dest['name'] as String,
                            dest['lat'] as double,
                            dest['lng'] as double,
                          ),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIcons.mapPin(PhosphorIconsStyle.regular),
                          color: Colors.white60,
                          size: 13.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          dest['name'] as String,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
