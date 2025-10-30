class User {
  final String id;
  final String name;
  final String? employeeCode;
  final String? designation;
  final String? avatar;
  final String? mobile;
  final String? email;
  final String? address;
  final String? dateOfBirth;
  final String? parentName;
  final String? employmentType;
  final String? educationalQln;
  final String? technicalQln;
  final String? postAssigned;
  final String? workplace;
  final String? postPerQualification;
  final String? dateOfEngagement;
  final String? dateOfRetirement;
  final String? skillCategory;
  final String? skillAtPresent;
  final String? engagementCardNo;

  final Office? office;
  final List<Document> documents;
  final RemunerationDetail? remunerationDetail;
  final List<Transfer> transfers;
  final List<EngagementCard> engagementCards;

  User({
    required this.id,
    required this.name,
    this.employeeCode,
    this.designation,
    this.avatar,
    this.mobile,
    this.email,
    this.address,
    this.dateOfBirth,
    this.parentName,
    this.employmentType,
    this.educationalQln,
    this.technicalQln,
    this.postAssigned,
    this.workplace,
    this.postPerQualification,
    this.dateOfEngagement,
    this.dateOfRetirement,
    this.skillCategory,
    this.skillAtPresent,
    this.engagementCardNo,
    this.office,
    this.documents = const [],
    this.remunerationDetail,
    this.transfers = const [],
    this.engagementCards = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      employeeCode: json['employee_code'],
      designation: json['designation'],
      avatar: json['avatar'],
      mobile: json['mobile'],
      email: json['email'],
      address: json['address'],
      dateOfBirth: json['date_of_birth'],
      parentName: json['parent_name'],
      employmentType: json['employment_type'],
      educationalQln: json['educational_qln'],
      technicalQln: json['technical_qln'],
      postAssigned: json['post_assigned'],
      workplace: json['name_of_workplace'],
      postPerQualification: json['post_per_qualification'],
      dateOfEngagement: json['date_of_engagement'],
      dateOfRetirement: json['date_of_retirement'],
      skillCategory: json['skill_category'],
      skillAtPresent: json['skill_at_present'],
      engagementCardNo: json['engagement_card_no'],
      office: json['office'] != null ? Office.fromJson(json['office']) : null,
      documents: json['documents'] != null
          ? List<Document>.from(json['documents'].map((x) => Document.fromJson(x)))
          : [],
      remunerationDetail: json['remuneration_detail'] != null
          ? RemunerationDetail.fromJson(json['remuneration_detail'])
          : null,
      transfers: json['transfers'] != null
          ? List<Transfer>.from(json['transfers'].map((x) => Transfer.fromJson(x)))
          : [],
      engagementCards: json['engagement_card'] != null
          ? List<EngagementCard>.from(json['engagement_card'].map((x) => EngagementCard.fromJson(x)))
          : [],
    );
  }
}

class Office {
  final String? name;
  final String? type;
  final String? location;

  Office({this.name, this.type, this.location});

  factory Office.fromJson(Map<String, dynamic> json) {
    return Office(
      name: json['name'],
      type: json['type'],
      location: json['location'],
    );
  }
}

class Document {
  final int? id;
  final String? path;
  final String? name;
  final String? mime;
  final DocumentType? type;
  final String? uploadDate;

  Document({this.id, this.path, this.name, this.mime, this.type, this.uploadDate});

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'],
      path: json['path'],
      name: json['name'],
      mime: json['mime'],
      type: json['type'] != null ? DocumentType.fromJson(json['type']) : null,
      uploadDate: json['upload_date'],
    );
  }
}

class DocumentType {
  final String? name;
  final String? description;

  DocumentType({this.name, this.description});

  factory DocumentType.fromJson(Map<String, dynamic> json) {
    return DocumentType(
      name: json['name'],
      description: json['description'],
    );
  }
}

class RemunerationDetail {
  final String? remuneration;
  final String? payMatrix;
  final String? medicalPercentage;
  final String? medicalAmount;
  final String? total;
  final String? roundTotal;
  final String? nextIncrementDate;

  RemunerationDetail({
    this.remuneration,
    this.payMatrix,
    this.medicalPercentage,
    this.medicalAmount,
    this.total,
    this.roundTotal,
    this.nextIncrementDate,
  });

  factory RemunerationDetail.fromJson(Map<String, dynamic> json) {
    return RemunerationDetail(
      remuneration: json['remuneration'],
      payMatrix: json['pay_matrix'],
      medicalPercentage: json['medical_percentage'],
      medicalAmount: json['medical_amount'],
      total: json['total'],
      roundTotal: json['round_total'],
      nextIncrementDate: json['next_increment_date'],
    );
  }
}

// class Transfer {
//   final String? fromOffice;
//   final String? toOffice;
//   final String? date;

//   Transfer({this.fromOffice, this.toOffice, this.date});

//   factory Transfer.fromJson(Map<String, dynamic> json) {
//     return Transfer(
//       fromOffice: json['from_office'],
//       toOffice: json['to_office'],
//       date: json['date'],
//     );
//   }
// }
// Add this to your models file
class Transfer {
  final int? id;
  final String? transferDate;
  final String? supportingDocument;
  final Office? oldOffice;
  final Office? newOffice;

  Transfer({
    this.id,
    this.transferDate,
    this.supportingDocument,
    this.oldOffice,
    this.newOffice,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) {
    return Transfer(
      id: json['id'],
      transferDate: json['transfer_date'],
      supportingDocument: json['supporting_document'],
      oldOffice: json['old_office'] != null ? Office.fromJson(json['old_office']) : null,
      newOffice: json['new_office'] != null ? Office.fromJson(json['new_office']) : null,
    );
  }
}

class EngagementCard {
  final String? cardNumber;
  final String? workplace;

  EngagementCard({this.cardNumber, this.workplace});

  factory EngagementCard.fromJson(Map<String, dynamic> json) {
    return EngagementCard(
      cardNumber: json['engagement_card_no'],
      workplace: json['name_of_workplace'],
    );
  }
}
