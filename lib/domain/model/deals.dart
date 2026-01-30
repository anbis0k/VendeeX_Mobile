/// id : "a0a83f85-ecb2-4c5b-8926-ff10b2da625e"
/// title : "Test mob "
/// description : "he test "
/// totalCost : 59
/// photo : "http://18.158.84.199:3001/images/97bfefb9-af22-473f-a767-a81e4069b1ed/f587fd2c.png"
/// shippingDate : "2020-11-16T14:45:00.219+02:00"
/// role : "Seller"
/// dealId : "#00000003"
/// status : 1
/// offerId : "97bfefb9-af22-473f-a767-a81e4069b1ed"
/// memberId : "e477d483-e12c-4bed-bd86-09db618828ab"
/// vendorId : "d812f1f7-44a4-4002-b5e4-3bd7408445e4"
/// isVendorAccepted : true
/// createdAt : "2020-11-16T11:45:52.928Z"
/// history : [{"status":0,"time":"2020-11-16T11:45:52.928Z"},{"status":1,"time":"2020-11-16T11:52:35.113Z"}]

class Deals {
  String? _id;
  String? _title;
  String? _description;
  num? _totalCost;
  String? _photo;
  String? _shippingDate;
  String? _role;
  String? _dealId;
  int? _status;
  String? _offerId;
  String? _memberId;
  String? _vendorId;
  bool? _isVendorAccepted;
  String? _createdAt;
  List<History>? _history;

  String? get id => _id;

  String? get title => _title;

  String? get description => _description;

  num? get totalCost => _totalCost;

  String? get photo => _photo;

  String? get shippingDate => _shippingDate;

  String? get role => _role;

  String? get dealId => _dealId;

  int? get status => _status;

  String? get offerId => _offerId;

  String? get memberId => _memberId;

  String? get vendorId => _vendorId;

  bool? get isVendorAccepted => _isVendorAccepted;

  String? get createdAt => _createdAt;

  List<History>? get history => _history;

  Deals(
      {String? id,
      String? title,
      String? description,
      num? totalCost,
      String? photo,
      String? shippingDate,
      String? role,
      String? dealId,
      int? status,
      String? offerId,
      String? memberId,
      String? vendorId,
      bool? isVendorAccepted,
      String? createdAt,
      List<History>? history}) {
    _id = id;
    _title = title;
    _description = description;
    _totalCost = totalCost;
    _photo = photo;
    _shippingDate = shippingDate;
    _role = role;
    _dealId = dealId;
    _status = status;
    _offerId = offerId;
    _memberId = memberId;
    _vendorId = vendorId;
    _isVendorAccepted = isVendorAccepted;
    _createdAt = createdAt;
    _history = history;
  }

  Deals.fromJson(dynamic json) {
    _id = json["id"];
    _title = json["title"];
    _description = json["description"];
    _totalCost = json["totalCost"];
    _photo = json["photo"];
    _shippingDate = json["shippingDate"];
    _role = json["role"];
    _dealId = json["dealId"];
    _status = json["status"];
    _offerId = json["offerId"];
    _memberId = json["memberId"];
    _vendorId = json["vendorId"];
    _isVendorAccepted = json["isVendorAccepted"];
    _createdAt = json["createdAt"];
    if (json["history"] != null) {
      _history = [];
      json["history"].forEach((v) {
        _history!.add(History.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    map["id"] = _id;
    map["title"] = _title;
    map["description"] = _description;
    map["totalCost"] = _totalCost;
    map["photo"] = _photo;
    map["shippingDate"] = _shippingDate;
    map["role"] = _role;
    map["dealId"] = _dealId;
    map["status"] = _status;
    map["offerId"] = _offerId;
    map["memberId"] = _memberId;
    map["vendorId"] = _vendorId;
    map["isVendorAccepted"] = _isVendorAccepted;
    map["createdAt"] = _createdAt;
    if (_history != null) {
      map["history"] = _history!.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// status : 0
/// time : "2020-11-16T11:45:52.928Z"

class History {
  int? _status;
  String? _time;

  int? get status => _status;

  String? get time => _time;

  History({int? status, String? time}) {
    _status = status;
    _time = time;
  }

  History.fromJson(dynamic json) {
    _status = json["status"];
    _time = json["time"];
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    map["status"] = _status;
    map["time"] = _time;
    return map;
  }
}

class DealPay {
  num? amount;
  String? currency;
  String? dealId;
  String? image;
  String? name;
  int? quantity;

  DealPay(
      {this.amount,
      this.currency = 'AUD',
      this.dealId,
      this.image,
      this.name,
      this.quantity = 1});

  factory DealPay.fromJson(Map<String, dynamic> json) {
    return DealPay(
      amount: json['amount'],
      currency: json['currency'],
      dealId: json['dealId'],
      image: json['image'],
      name: json['name'],
      quantity: json['quantity'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['amount'] = this.amount != null ? this.amount : 100;
    data['currency'] = this.currency;
    data['dealId'] = this.dealId;
    data['image'] = this.image;
    data['name'] = this.name;
    data['quantity'] = this.quantity;
    return data;
  }
}

class TokenToStripe {
  String? id;

  TokenToStripe({this.id});

  factory TokenToStripe.fromJson(Map<String, dynamic> json) {
    return TokenToStripe(
      id: json['id'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    return data;
  }
}

class FeedBackDeal {
  String? dealId;
  String? description;
  int? score;

  FeedBackDeal({this.dealId, this.description, this.score});

  factory FeedBackDeal.fromJson(Map<String, dynamic> json) {
    return FeedBackDeal(
      dealId: json['dealId'],
      description: json['description'],
      score: json['score'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dealId'] = this.dealId;
    data['description'] = this.description;
    data['score'] = this.score;
    return data;
  }
}
