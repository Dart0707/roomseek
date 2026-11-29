part of 'generated.dart';

class GetUserReservationsVariablesBuilder {
  String userId;

  final FirebaseDataConnect _dataConnect;
  GetUserReservationsVariablesBuilder(this._dataConnect, {required  this.userId,});
  Deserializer<GetUserReservationsData> dataDeserializer = (dynamic json)  => GetUserReservationsData.fromJson(jsonDecode(json));
  Serializer<GetUserReservationsVariables> varsSerializer = (GetUserReservationsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetUserReservationsData, GetUserReservationsVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetUserReservationsData, GetUserReservationsVariables> ref() {
    GetUserReservationsVariables vars= GetUserReservationsVariables(userId: userId,);
    return _dataConnect.query("GetUserReservations", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetUserReservationsReservations {
  final String reservationId;
  final String idNum;
  final String roomId;
  final GetUserReservationsReservationsRoomInfo roomInfo;
  final String date;
  final String fromTime;
  final String toTime;
  final String reason;
  final EnumValue<ReservationStatus> status;
  GetUserReservationsReservations.fromJson(dynamic json):
  
  reservationId = nativeFromJson<String>(json['reservationId']),
  idNum = nativeFromJson<String>(json['idNum']),
  roomId = nativeFromJson<String>(json['roomId']),
  roomInfo = GetUserReservationsReservationsRoomInfo.fromJson(json['roomInfo']),
  date = nativeFromJson<String>(json['date']),
  fromTime = nativeFromJson<String>(json['fromTime']),
  toTime = nativeFromJson<String>(json['toTime']),
  reason = nativeFromJson<String>(json['reason']),
  status = reservationStatusDeserializer(json['status']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserReservationsReservations otherTyped = other as GetUserReservationsReservations;
    return reservationId == otherTyped.reservationId && 
    idNum == otherTyped.idNum && 
    roomId == otherTyped.roomId && 
    roomInfo == otherTyped.roomInfo && 
    date == otherTyped.date && 
    fromTime == otherTyped.fromTime && 
    toTime == otherTyped.toTime && 
    reason == otherTyped.reason && 
    status == otherTyped.status;
    
  }
  @override
  int get hashCode => Object.hashAll([reservationId.hashCode, idNum.hashCode, roomId.hashCode, roomInfo.hashCode, date.hashCode, fromTime.hashCode, toTime.hashCode, reason.hashCode, status.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reservationId'] = nativeToJson<String>(reservationId);
    json['idNum'] = nativeToJson<String>(idNum);
    json['roomId'] = nativeToJson<String>(roomId);
    json['roomInfo'] = roomInfo.toJson();
    json['date'] = nativeToJson<String>(date);
    json['fromTime'] = nativeToJson<String>(fromTime);
    json['toTime'] = nativeToJson<String>(toTime);
    json['reason'] = nativeToJson<String>(reason);
    json['status'] = 
    reservationStatusSerializer(status)
    ;
    return json;
  }

  GetUserReservationsReservations({
    required this.reservationId,
    required this.idNum,
    required this.roomId,
    required this.roomInfo,
    required this.date,
    required this.fromTime,
    required this.toTime,
    required this.reason,
    required this.status,
  });
}

@immutable
class GetUserReservationsReservationsRoomInfo {
  final String roomNumber;
  final String building;
  final int floor;
  GetUserReservationsReservationsRoomInfo.fromJson(dynamic json):
  
  roomNumber = nativeFromJson<String>(json['roomNumber']),
  building = nativeFromJson<String>(json['building']),
  floor = nativeFromJson<int>(json['floor']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserReservationsReservationsRoomInfo otherTyped = other as GetUserReservationsReservationsRoomInfo;
    return roomNumber == otherTyped.roomNumber && 
    building == otherTyped.building && 
    floor == otherTyped.floor;
    
  }
  @override
  int get hashCode => Object.hashAll([roomNumber.hashCode, building.hashCode, floor.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['roomNumber'] = nativeToJson<String>(roomNumber);
    json['building'] = nativeToJson<String>(building);
    json['floor'] = nativeToJson<int>(floor);
    return json;
  }

  GetUserReservationsReservationsRoomInfo({
    required this.roomNumber,
    required this.building,
    required this.floor,
  });
}

@immutable
class GetUserReservationsData {
  final List<GetUserReservationsReservations> reservations;
  GetUserReservationsData.fromJson(dynamic json):
  
  reservations = (json['reservations'] as List<dynamic>)
        .map((e) => GetUserReservationsReservations.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserReservationsData otherTyped = other as GetUserReservationsData;
    return reservations == otherTyped.reservations;
    
  }
  @override
  int get hashCode => reservations.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reservations'] = reservations.map((e) => e.toJson()).toList();
    return json;
  }

  GetUserReservationsData({
    required this.reservations,
  });
}

@immutable
class GetUserReservationsVariables {
  final String userId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetUserReservationsVariables.fromJson(Map<String, dynamic> json):
  
  userId = nativeFromJson<String>(json['userId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetUserReservationsVariables otherTyped = other as GetUserReservationsVariables;
    return userId == otherTyped.userId;
    
  }
  @override
  int get hashCode => userId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['userId'] = nativeToJson<String>(userId);
    return json;
  }

  GetUserReservationsVariables({
    required this.userId,
  });
}

