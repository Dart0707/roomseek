part of 'generated.dart';

class CreateReservationVariablesBuilder {
  String roomId;
  String idNum;
  String date;
  String fromTime;
  String toTime;
  String reason;

  final FirebaseDataConnect _dataConnect;
  CreateReservationVariablesBuilder(this._dataConnect, {required  this.roomId,required  this.idNum,required  this.date,required  this.fromTime,required  this.toTime,required  this.reason,});
  Deserializer<CreateReservationData> dataDeserializer = (dynamic json)  => CreateReservationData.fromJson(jsonDecode(json));
  Serializer<CreateReservationVariables> varsSerializer = (CreateReservationVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateReservationData, CreateReservationVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateReservationData, CreateReservationVariables> ref() {
    CreateReservationVariables vars= CreateReservationVariables(roomId: roomId,idNum: idNum,date: date,fromTime: fromTime,toTime: toTime,reason: reason,);
    return _dataConnect.mutation("CreateReservation", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateReservationReservationInsert {
  final String reservationId;
  CreateReservationReservationInsert.fromJson(dynamic json):
  
  reservationId = nativeFromJson<String>(json['reservationId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReservationReservationInsert otherTyped = other as CreateReservationReservationInsert;
    return reservationId == otherTyped.reservationId;
    
  }
  @override
  int get hashCode => reservationId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reservationId'] = nativeToJson<String>(reservationId);
    return json;
  }

  CreateReservationReservationInsert({
    required this.reservationId,
  });
}

@immutable
class CreateReservationData {
  final CreateReservationReservationInsert reservation_insert;
  CreateReservationData.fromJson(dynamic json):
  
  reservation_insert = CreateReservationReservationInsert.fromJson(json['reservation_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReservationData otherTyped = other as CreateReservationData;
    return reservation_insert == otherTyped.reservation_insert;
    
  }
  @override
  int get hashCode => reservation_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reservation_insert'] = reservation_insert.toJson();
    return json;
  }

  CreateReservationData({
    required this.reservation_insert,
  });
}

@immutable
class CreateReservationVariables {
  final String roomId;
  final String idNum;
  final String date;
  final String fromTime;
  final String toTime;
  final String reason;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateReservationVariables.fromJson(Map<String, dynamic> json):
  
  roomId = nativeFromJson<String>(json['roomId']),
  idNum = nativeFromJson<String>(json['idNum']),
  date = nativeFromJson<String>(json['date']),
  fromTime = nativeFromJson<String>(json['fromTime']),
  toTime = nativeFromJson<String>(json['toTime']),
  reason = nativeFromJson<String>(json['reason']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReservationVariables otherTyped = other as CreateReservationVariables;
    return roomId == otherTyped.roomId && 
    idNum == otherTyped.idNum && 
    date == otherTyped.date && 
    fromTime == otherTyped.fromTime && 
    toTime == otherTyped.toTime && 
    reason == otherTyped.reason;
    
  }
  @override
  int get hashCode => Object.hashAll([roomId.hashCode, idNum.hashCode, date.hashCode, fromTime.hashCode, toTime.hashCode, reason.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['roomId'] = nativeToJson<String>(roomId);
    json['idNum'] = nativeToJson<String>(idNum);
    json['date'] = nativeToJson<String>(date);
    json['fromTime'] = nativeToJson<String>(fromTime);
    json['toTime'] = nativeToJson<String>(toTime);
    json['reason'] = nativeToJson<String>(reason);
    return json;
  }

  CreateReservationVariables({
    required this.roomId,
    required this.idNum,
    required this.date,
    required this.fromTime,
    required this.toTime,
    required this.reason,
  });
}

