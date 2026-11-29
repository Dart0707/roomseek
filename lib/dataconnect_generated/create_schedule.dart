part of 'generated.dart';

class CreateScheduleVariablesBuilder {
  String roomId;
  String day;
  String fromTime;
  String toTime;

  final FirebaseDataConnect _dataConnect;
  CreateScheduleVariablesBuilder(this._dataConnect, {required  this.roomId,required  this.day,required  this.fromTime,required  this.toTime,});
  Deserializer<CreateScheduleData> dataDeserializer = (dynamic json)  => CreateScheduleData.fromJson(jsonDecode(json));
  Serializer<CreateScheduleVariables> varsSerializer = (CreateScheduleVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateScheduleData, CreateScheduleVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateScheduleData, CreateScheduleVariables> ref() {
    CreateScheduleVariables vars= CreateScheduleVariables(roomId: roomId,day: day,fromTime: fromTime,toTime: toTime,);
    return _dataConnect.mutation("CreateSchedule", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateScheduleScheduleInsert {
  final String schedId;
  CreateScheduleScheduleInsert.fromJson(dynamic json):
  
  schedId = nativeFromJson<String>(json['schedId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateScheduleScheduleInsert otherTyped = other as CreateScheduleScheduleInsert;
    return schedId == otherTyped.schedId;
    
  }
  @override
  int get hashCode => schedId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['schedId'] = nativeToJson<String>(schedId);
    return json;
  }

  CreateScheduleScheduleInsert({
    required this.schedId,
  });
}

@immutable
class CreateScheduleData {
  final CreateScheduleScheduleInsert schedule_insert;
  CreateScheduleData.fromJson(dynamic json):
  
  schedule_insert = CreateScheduleScheduleInsert.fromJson(json['schedule_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateScheduleData otherTyped = other as CreateScheduleData;
    return schedule_insert == otherTyped.schedule_insert;
    
  }
  @override
  int get hashCode => schedule_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['schedule_insert'] = schedule_insert.toJson();
    return json;
  }

  CreateScheduleData({
    required this.schedule_insert,
  });
}

@immutable
class CreateScheduleVariables {
  final String roomId;
  final String day;
  final String fromTime;
  final String toTime;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateScheduleVariables.fromJson(Map<String, dynamic> json):
  
  roomId = nativeFromJson<String>(json['roomId']),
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

    final CreateScheduleVariables otherTyped = other as CreateScheduleVariables;
    return roomId == otherTyped.roomId && 
    day == otherTyped.day && 
    fromTime == otherTyped.fromTime && 
    toTime == otherTyped.toTime;
    
  }
  @override
  int get hashCode => Object.hashAll([roomId.hashCode, day.hashCode, fromTime.hashCode, toTime.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['roomId'] = nativeToJson<String>(roomId);
    json['day'] = nativeToJson<String>(day);
    json['fromTime'] = nativeToJson<String>(fromTime);
    json['toTime'] = nativeToJson<String>(toTime);
    return json;
  }

  CreateScheduleVariables({
    required this.roomId,
    required this.day,
    required this.fromTime,
    required this.toTime,
  });
}

