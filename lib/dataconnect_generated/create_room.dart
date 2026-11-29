part of 'generated.dart';

class CreateRoomVariablesBuilder {
  String roomNumber;
  String building;
  int floor;

  final FirebaseDataConnect _dataConnect;
  CreateRoomVariablesBuilder(this._dataConnect, {required  this.roomNumber,required  this.building,required  this.floor,});
  Deserializer<CreateRoomData> dataDeserializer = (dynamic json)  => CreateRoomData.fromJson(jsonDecode(json));
  Serializer<CreateRoomVariables> varsSerializer = (CreateRoomVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateRoomData, CreateRoomVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateRoomData, CreateRoomVariables> ref() {
    CreateRoomVariables vars= CreateRoomVariables(roomNumber: roomNumber,building: building,floor: floor,);
    return _dataConnect.mutation("CreateRoom", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateRoomRoomInsert {
  final String roomId;
  CreateRoomRoomInsert.fromJson(dynamic json):
  
  roomId = nativeFromJson<String>(json['roomId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateRoomRoomInsert otherTyped = other as CreateRoomRoomInsert;
    return roomId == otherTyped.roomId;
    
  }
  @override
  int get hashCode => roomId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['roomId'] = nativeToJson<String>(roomId);
    return json;
  }

  CreateRoomRoomInsert({
    required this.roomId,
  });
}

@immutable
class CreateRoomData {
  final CreateRoomRoomInsert room_insert;
  CreateRoomData.fromJson(dynamic json):
  
  room_insert = CreateRoomRoomInsert.fromJson(json['room_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateRoomData otherTyped = other as CreateRoomData;
    return room_insert == otherTyped.room_insert;
    
  }
  @override
  int get hashCode => room_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['room_insert'] = room_insert.toJson();
    return json;
  }

  CreateRoomData({
    required this.room_insert,
  });
}

@immutable
class CreateRoomVariables {
  final String roomNumber;
  final String building;
  final int floor;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateRoomVariables.fromJson(Map<String, dynamic> json):
  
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

    final CreateRoomVariables otherTyped = other as CreateRoomVariables;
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

  CreateRoomVariables({
    required this.roomNumber,
    required this.building,
    required this.floor,
  });
}

