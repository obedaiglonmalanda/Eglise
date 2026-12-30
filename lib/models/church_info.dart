class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.day,
    required this.title,
    required this.time,
    required this.description,
    required this.type,
  });

  final String id;
  final String day;
  final String title;
  final String time;
  final String description;
  final String type;

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id'] as String,
      day: json['day'] as String,
      title: json['title'] as String,
      time: json['time'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
    );
  }
}

class ChurchAnnouncement {
  const ChurchAnnouncement({
    required this.id,
    required this.title,
    required this.date,
    required this.category,
    required this.body,
  });

  final String id;
  final String title;
  final String date;
  final String category;
  final String body;

  factory ChurchAnnouncement.fromJson(Map<String, dynamic> json) {
    return ChurchAnnouncement(
      id: json['id'] as String,
      title: json['title'] as String,
      date: json['date'] as String,
      category: json['category'] as String,
      body: json['body'] as String,
    );
  }
}

class GivingMethod {
  const GivingMethod({
    required this.id,
    required this.provider,
    required this.accountName,
    required this.number,
    required this.note,
    required this.isPlaceholder,
  });

  final String id;
  final String provider;
  final String accountName;
  final String number;
  final String note;
  final bool isPlaceholder;

  factory GivingMethod.fromJson(Map<String, dynamic> json) {
    return GivingMethod(
      id: json['id'] as String,
      provider: json['provider'] as String,
      accountName: json['accountName'] as String,
      number: json['number'] as String,
      note: json['note'] as String,
      isPlaceholder: (json['isPlaceholder'] as bool?) ?? false,
    );
  }
}

class ChurchInfo {
  const ChurchInfo({
    required this.churchName,
    required this.subtitle,
    required this.mission,
    required this.addressLabel,
    required this.mapsUrl,
    required this.pastorName,
    required this.phoneDisplay,
    required this.phoneDial,
    required this.email,
    required this.schedule,
    required this.announcements,
    required this.givingMethods,
  });

  final String churchName;
  final String subtitle;
  final String mission;
  final String addressLabel;
  final String mapsUrl;
  final String pastorName;
  final String phoneDisplay;
  final String phoneDial;
  final String email;
  final List<ScheduleItem> schedule;
  final List<ChurchAnnouncement> announcements;
  final List<GivingMethod> givingMethods;

  factory ChurchInfo.fromJson(Map<String, dynamic> json) {
    return ChurchInfo(
      churchName: json['churchName'] as String,
      subtitle: json['subtitle'] as String,
      mission: json['mission'] as String,
      addressLabel: json['addressLabel'] as String,
      mapsUrl: json['mapsUrl'] as String,
      pastorName: json['pastorName'] as String,
      phoneDisplay: json['phoneDisplay'] as String,
      phoneDial: json['phoneDial'] as String,
      email: json['email'] as String,
      schedule: (json['schedule'] as List<dynamic>)
          .map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      announcements: (json['announcements'] as List<dynamic>)
          .map((e) => ChurchAnnouncement.fromJson(e as Map<String, dynamic>))
          .toList(),
      givingMethods: (json['givingMethods'] as List<dynamic>)
          .map((e) => GivingMethod.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
