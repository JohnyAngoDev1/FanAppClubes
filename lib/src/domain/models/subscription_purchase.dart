class SubscriptionPurchase {
  final String names;
  final String lastNames;
  final String documentType;
  final String documentId;
  final String cellphone;
  final String email;
  final String main;
  final String abono;
  final bool isMain;
  final bool isChild;

  SubscriptionPurchase({
    required this.names,
    required this.lastNames,
    required this.documentType,
    required this.documentId,
    required this.cellphone,
    required this.email,
    required this.main,
    required this.abono,
    required this.isMain,
    required this.isChild,
  });

  factory SubscriptionPurchase.fromJson(Map<String, dynamic> json) {
    return SubscriptionPurchase(
      names: json['names'],
      lastNames: json['last_names'],
      documentType: json['document_type'],
      documentId: json['document_id'],
      cellphone: json['cellphone'],
      email: json['email'],
      main: json['main'],
      abono: json['abono'],
      isMain: json['isMain'],
      isChild: json['isChild'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'names': names,
      'last_names': lastNames,
      'document_type': documentType,
      'document_id': documentId,
      'cellphone': cellphone,
      'email': email,
      'main': main,
      'abono': abono,
      'isMain': isMain,
      'isChild': isChild,
    };
  }

  // Helper getter para el nombre completo
  String get fullName => '$names $lastNames';

  // Helper method para crear una copia con modificaciones
  SubscriptionPurchase copyWith({
    String? names,
    String? lastNames,
    String? documentType,
    String? documentId,
    String? cellphone,
    String? email,
    String? main,
    String? abono,
    bool? isMain,
    bool? isChild,
  }) {
    return SubscriptionPurchase(
      names: names ?? this.names,
      lastNames: lastNames ?? this.lastNames,
      documentType: documentType ?? this.documentType,
      documentId: documentId ?? this.documentId,
      cellphone: cellphone ?? this.cellphone,
      email: email ?? this.email,
      main: main ?? this.main,
      abono: abono ?? this.abono,
      isMain: isMain ?? this.isMain,
      isChild: isChild ?? this.isChild,
    );
  }

  @override
  String toString() {
    return 'SubscriptionPurchase(names: $names, lastNames: $lastNames, documentType: $documentType, documentId: $documentId, cellphone: $cellphone, email: $email, main: $main, abono: $abono, isMain: $isMain, isChild: $isChild)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubscriptionPurchase &&
        other.names == names &&
        other.lastNames == lastNames &&
        other.documentType == documentType &&
        other.documentId == documentId &&
        other.cellphone == cellphone &&
        other.email == email &&
        other.main == main &&
        other.abono == abono &&
        other.isMain == isMain &&
        other.isChild == isChild;
  }

  @override
  int get hashCode {
    return names.hashCode ^
        lastNames.hashCode ^
        documentType.hashCode ^
        documentId.hashCode ^
        cellphone.hashCode ^
        email.hashCode ^
        main.hashCode ^
        abono.hashCode ^
        isMain.hashCode ^
        isChild.hashCode;
  }
}
