part of 'generated.dart';

class ListReservationsVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  ListReservationsVariablesBuilder(this._dataConnect, );
  Deserializer<ListReservationsData> dataDeserializer = (dynamic json)  => ListReservationsData.fromJson(jsonDecode(json));
  
  Future<QueryResult<ListReservationsData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<ListReservationsData, void> ref() {
    
    return _dataConnect.query("ListReservations", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class ListReservationsReservations {
  final String reservationId;
  final String roomId;
  final String idNum;
  final String date;
  final String fromTime;
  final String toTime;
  final EnumValue<ReservationStatus> status;
  ListReservationsReservations.fromJson(dynamic json):
  
  reservationId = nativeFromJson<String>(json['reservationId']),
  roomId = nativeFromJson<String>(json['roomId']),
  idNum = nativeFromJson<String>(json['idNum']),
  date = nativeFromJson<String>(json['date']),
  fromTime = nativeFromJson<String>(json['fromTime']),
  toTime = nativeFromJson<String>(json['toTime']),
  status = reservationStatusDeserializer(json['status']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListReservationsReservations otherTyped = other as ListReservationsReservations;
    return reservationId == otherTyped.reservationId && 
    roomId == otherTyped.roomId && 
    idNum == otherTyped.idNum && 
    date == otherTyped.date && 
    fromTime == otherTyped.fromTime && 
    toTime == otherTyped.toTime && 
    status == otherTyped.status;
    
  }
  @override
  int get hashCode => Object.hashAll([reservationId.hashCode, roomId.hashCode, idNum.hashCode, date.hashCode, fromTime.hashCode, toTime.hashCode, status.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reservationId'] = nativeToJson<String>(reservationId);
    json['roomId'] = nativeToJson<String>(roomId);
    json['idNum'] = nativeToJson<String>(idNum);
    json['date'] = nativeToJson<String>(date);
    json['fromTime'] = nativeToJson<String>(fromTime);
    json['toTime'] = nativeToJson<String>(toTime);
    json['status'] = 
    reservationStatusSerializer(status)
    ;
    return json;
  }

  ListReservationsReservations({
    required this.reservationId,
    required this.roomId,
    required this.idNum,
    required this.date,
    required this.fromTime,
    required this.toTime,
    required this.status,
  });
}

@immutable
class ListReservationsData {
  final List<ListReservationsReservations> reservations;
  ListReservationsData.fromJson(dynamic json):
  
  reservations = (json['reservations'] as List<dynamic>)
        .map((e) => ListReservationsReservations.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListReservationsData otherTyped = other as ListReservationsData;
    return reservations == otherTyped.reservations;
    
  }
  @override
  int get hashCode => reservations.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['reservations'] = reservations.map((e) => e.toJson()).toList();
    return json;
  }

  ListReservationsData({
    required this.reservations,
  });
}

