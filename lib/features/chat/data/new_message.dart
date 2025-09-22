class NewMessage {

  final String profileImage; // Path or URL for the profile image
  final String name;         // Name of the sender
  final String text;         // Message content
  final String timestamp;    // Date and time in string format
  final bool isRead;         // Read status: true for read, false for unread

  NewMessage({
    required this.profileImage,
    required this.name,
    required this.text,
    required this.timestamp,
    this.isRead = false,     // Default to false (unread)
  });
}
