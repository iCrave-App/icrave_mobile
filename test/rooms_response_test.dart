import 'package:flutter_test/flutter_test.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';

Map<String, dynamic> _roomJson(Object groupCreator) => {
      '_id': 'room-1',
      'roomName': 'Test Room',
      'groupId': 'group-1',
      'avatar': '',
      'description': 'A test room',
      'roomType': 'FREE',
      'memberCount': 0,
      'isMember': false,
      'category': {
        '_id': 'category-1',
        'name': 'Test',
        'description': 'Test category',
        'isActive': true,
        'createdBy': 'user-1',
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-01T00:00:00.000Z',
      },
      'groupCreator': groupCreator,
    };

void main() {
  test('accepts an empty groupCreator object', () {
    final room = ChatRoom.fromJson(_roomJson(<String, dynamic>{}));

    expect(room.groupCreator, isNull);
  });

  test('still parses a populated groupCreator object', () {
    final room = ChatRoom.fromJson(_roomJson({
      '_id': 'creator-1',
      'firstName': 'Adanna',
      'bio': null,
      'agoraUsername': 'user-1',
      'address': 'Lagos',
      'pictures': <Map<String, dynamic>>[],
    }));

    expect(room.groupCreator?.id, 'creator-1');
    expect(room.groupCreator?.firstName, 'Adanna');
  });
}
