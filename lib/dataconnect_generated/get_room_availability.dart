part of 'generated.dart';

class GetRoomAvailabilityVariablesBuilder {
  String fromTime;
  String toTime;
  String day;

  final FirebaseDataConnect _dataConnect;
  GetRoomAvailabilityVariablesBuilder(this._dataConnect, {required  this.fromTime,required  this.toTime,required  this.day,});
  Deserializer<GetRoomAvailabilityData> dataDeserializer = (dynamic json)  => GetRoomAvailabilityData.fromJson(jsonDecode(json));
  Serializer<GetRoomAvailabilityVariables> varsSerializer = (GetRoomAvailabilityVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetRoomAvailabilityData, GetRoomAvailabilityVariables>> execute({QueryFetchPolicy fetchPolicy = QueryFetchPolicy.preferCache}) {
    return ref().execute(fetchPolicy: fetchPolicy);
  }

  QueryRef<GetRoomAvailabilityData, GetRoomAvailabilityVariables> ref() {
    GetRoomAvailabilityVariables vars= GetRoomAvailabilityVariables(fromTime: fromTime,toTime: toTime,day: day,);
    return _dataConnect.query("GetRoomAvailability", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetRoomAvailabilityData {
  final List<AnyValue>? select_;
  GetRoomAvailabilityData.fromJson(dynamic json):
  
  select_ = json['_select'] == null ? null : (json['_select'] as List<dynamic>)
        .map((e) => AnyValue.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetRoomAvailabilityData otherTyped = other as GetRoomAvailabilityData;
    return select_ == otherTyped.select_;
    
  }
  @override
  int get hashCode => select_.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (select_ != null) {
      json['_select'] = select_?.map((e) => e!.toJson()).toList();
    }
    return json;
  }

  GetRoomAvailabilityData({
    this.select_,
  });
}

@immutable
class GetRoomAvailabilityVariables {
  final String fromTime;
  final String toTime;
  final String day;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetRoomAvailabilityVariables.fromJson(Map<String, dynamic> json):
  
  fromTime = nativeFromJson<String>(json['fromTime']),
  toTime = nativeFromJson<String>(json['toTime']),
  day = nativeFromJson<String>(json['day']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetRoomAvailabilityVariables otherTyped = other as GetRoomAvailabilityVariables;
    return fromTime == otherTyped.fromTime && 
    toTime == otherTyped.toTime && 
    day == otherTyped.day;
    
  }
  @override
  int get hashCode => Object.hashAll([fromTime.hashCode, toTime.hashCode, day.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['fromTime'] = nativeToJson<String>(fromTime);
    json['toTime'] = nativeToJson<String>(toTime);
    json['day'] = nativeToJson<String>(day);
    return json;
  }

  GetRoomAvailabilityVariables({
    required this.fromTime,
    required this.toTime,
    required this.day,
  });
}

