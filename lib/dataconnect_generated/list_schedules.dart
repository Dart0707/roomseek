part of 'generated.dart';

class ListSchedulesVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  ListSchedulesVariablesBuilder(this._dataConnect, );
  Deserializer<ListSchedulesData> dataDeserializer = (dynamic json)  => ListSchedulesData.fromJson(jsonDecode(json));
  
  Future<QueryResult<ListSchedulesData, void>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<ListSchedulesData, void> ref() {
    
    return _dataConnect.query("ListSchedules", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class ListSchedulesSchedules {
  final String schedId;
  final String roomId;
  final ListSchedulesSchedulesRoomInfo roomInfo;
  final String day;
  final String fromTime;
  final String toTime;
  ListSchedulesSchedules.fromJson(dynamic json):
  
  schedId = nativeFromJson<String>(json['schedId']),
  roomId = nativeFromJson<String>(json['roomId']),
  roomInfo = ListSchedulesSchedulesRoomInfo.fromJson(json['roomInfo']),
  day = nativeFromJson<String>(json['day']),
  fromTime = nativeFromJson<String>(json['fromTime']),
  toTime = nativeFromJson<String>(json['toTime']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListSchedulesSchedules otherTyped = other as ListSchedulesSchedules;
    return schedId == otherTyped.schedId && 
    roomId == otherTyped.roomId && 
    roomInfo == otherTyped.roomInfo && 
    day == otherTyped.day && 
    fromTime == otherTyped.fromTime && 
    toTime == otherTyped.toTime;
    
  }
  @override
  int get hashCode => Object.hashAll([schedId.hashCode, roomId.hashCode, roomInfo.hashCode, day.hashCode, fromTime.hashCode, toTime.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['schedId'] = nativeToJson<String>(schedId);
    json['roomId'] = nativeToJson<String>(roomId);
    json['roomInfo'] = roomInfo.toJson();
    json['day'] = nativeToJson<String>(day);
    json['fromTime'] = nativeToJson<String>(fromTime);
    json['toTime'] = nativeToJson<String>(toTime);
    return json;
  }

  ListSchedulesSchedules({
    required this.schedId,
    required this.roomId,
    required this.roomInfo,
    required this.day,
    required this.fromTime,
    required this.toTime,
  });
}

@immutable
class ListSchedulesSchedulesRoomInfo {
  final String roomNumber;
  final String building;
  final int floor;
  ListSchedulesSchedulesRoomInfo.fromJson(dynamic json):
  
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

    final ListSchedulesSchedulesRoomInfo otherTyped = other as ListSchedulesSchedulesRoomInfo;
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

  ListSchedulesSchedulesRoomInfo({
    required this.roomNumber,
    required this.building,
    required this.floor,
  });
}

@immutable
class ListSchedulesData {
  final List<ListSchedulesSchedules> schedules;
  ListSchedulesData.fromJson(dynamic json):
  
  schedules = (json['schedules'] as List<dynamic>)
        .map((e) => ListSchedulesSchedules.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListSchedulesData otherTyped = other as ListSchedulesData;
    return schedules == otherTyped.schedules;
    
  }
  @override
  int get hashCode => schedules.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['schedules'] = schedules.map((e) => e.toJson()).toList();
    return json;
  }

  ListSchedulesData({
    required this.schedules,
  });
}

