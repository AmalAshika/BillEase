class Bill {
  String billNo;
  String customerName;
  String phoneNumber;
  String date;
  double total;
  List<Map<String, dynamic>> items;

  Bill({
    required this.billNo,
    required this.customerName,
    required this.phoneNumber,
    required this.date,
    required this.total,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      "billNo": billNo,
      "customerName": customerName,
      "phoneNumber": phoneNumber,
      "date": date,
      "total": total,
      "items": items,
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      billNo: map["billNo"] ?? "",
      customerName: map["customerName"] ?? "",
      phoneNumber: map["phoneNumber"] ?? "",
      date: map["date"] ?? "",
      total: (map["total"] as num?)?.toDouble() ?? 0.0,
      items: List<Map<String, dynamic>>.from(
        map["items"] ?? [],
      ),
    );
  }

  Bill copyWith({
    String? billNo,
    String? customerName,
    String? phoneNumber,
    String? date,
    double? total,
    List<Map<String, dynamic>>? items,
  }) {
    return Bill(
      billNo: billNo ?? this.billNo,
      customerName: customerName ?? this.customerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      date: date ?? this.date,
      total: total ?? this.total,
      items: items ?? this.items,
    );
  }
}