library dataconnect_generated;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

part 'upsert_user.dart';

part 'create_schedule.dart';

part 'create_reservation.dart';

part 'create_room.dart';

part 'list_users.dart';

part 'list_schedules.dart';

part 'get_room_availability.dart';

part 'get_user_reservations.dart';

part 'list_reservations.dart';



  enum ReservationStatus {
    
      PENDING,
    
      APPROVED,
    
      REJECTED,
    
      CANCELLED,
    
  }
  
  String reservationStatusSerializer(EnumValue<ReservationStatus> e) {
    return e.stringValue;
  }
  EnumValue<ReservationStatus> reservationStatusDeserializer(dynamic data) {
    switch (data) {
      
      case 'PENDING':
        return const Known(ReservationStatus.PENDING);
      
      case 'APPROVED':
        return const Known(ReservationStatus.APPROVED);
      
      case 'REJECTED':
        return const Known(ReservationStatus.REJECTED);
      
      case 'CANCELLED':
        return const Known(ReservationStatus.CANCELLED);
      
      default:
        return Unknown(data);
    }
  }
  

  enum Role {
    
      STUDENT,
    
      TEACHER,
    
      ADMIN,
    
  }
  
  String roleSerializer(EnumValue<Role> e) {
    return e.stringValue;
  }
  EnumValue<Role> roleDeserializer(dynamic data) {
    switch (data) {
      
      case 'STUDENT':
        return const Known(Role.STUDENT);
      
      case 'TEACHER':
        return const Known(Role.TEACHER);
      
      case 'ADMIN':
        return const Known(Role.ADMIN);
      
      default:
        return Unknown(data);
    }
  }
  



String enumSerializer(Enum e) {
  return e.name;
}



/// A sealed class representing either a known enum value or an unknown string value.
@immutable
sealed class EnumValue<T extends Enum> {
  const EnumValue();

  

  /// The string representation of the value.
  String get stringValue;
  @override
  String toString() {
    return "EnumValue($stringValue)";
  }
}

/// Represents a known, valid enum value.
class Known<T extends Enum> extends EnumValue<T> {
  /// The actual enum value.
  final T value;

  const Known(this.value);

  @override
  String get stringValue => value.name;

  @override
  String toString() {
    return "Known($stringValue)";
  }
}
/// Represents an unknown or unrecognized enum value.
class Unknown extends EnumValue<Never> {
  /// The raw string value that couldn't be mapped to a known enum.
  @override
  final String stringValue;

  const Unknown(this.stringValue);
  @override
  String toString() {
    return "Unknown($stringValue)";
  }
}

class ExampleConnector {
  
  
  UpsertUserVariablesBuilder upsertUser ({required String idNum, required String name, required String college, required Role role, }) {
    return UpsertUserVariablesBuilder(dataConnect, idNum: idNum,name: name,college: college,role: role,);
  }
  
  
  CreateScheduleVariablesBuilder createSchedule ({required String roomId, required String day, required String fromTime, required String toTime, }) {
    return CreateScheduleVariablesBuilder(dataConnect, roomId: roomId,day: day,fromTime: fromTime,toTime: toTime,);
  }
  
  
  CreateReservationVariablesBuilder createReservation ({required String roomId, required String idNum, required String date, required String fromTime, required String toTime, required String reason, }) {
    return CreateReservationVariablesBuilder(dataConnect, roomId: roomId,idNum: idNum,date: date,fromTime: fromTime,toTime: toTime,reason: reason,);
  }
  
  
  CreateRoomVariablesBuilder createRoom ({required String roomNumber, required String building, required int floor, }) {
    return CreateRoomVariablesBuilder(dataConnect, roomNumber: roomNumber,building: building,floor: floor,);
  }
  
  
  ListUsersVariablesBuilder listUsers () {
    return ListUsersVariablesBuilder(dataConnect, );
  }
  
  
  ListSchedulesVariablesBuilder listSchedules () {
    return ListSchedulesVariablesBuilder(dataConnect, );
  }
  
  
  GetRoomAvailabilityVariablesBuilder getRoomAvailability ({required String fromTime, required String toTime, required String day, }) {
    return GetRoomAvailabilityVariablesBuilder(dataConnect, fromTime: fromTime,toTime: toTime,day: day,);
  }
  
  
  GetUserReservationsVariablesBuilder getUserReservations ({required String userId, }) {
    return GetUserReservationsVariablesBuilder(dataConnect, userId: userId,);
  }
  
  
  ListReservationsVariablesBuilder listReservations () {
    return ListReservationsVariablesBuilder(dataConnect, );
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'asia-southeast1',
    'example',
    'appdevroomseek',
  );

  ExampleConnector({required this.dataConnect});
  static ExampleConnector get instance {
    
    CacheSettings cacheSettings = CacheSettings(
      maxAge: Duration(milliseconds:0),
      storage: CacheStorage.persistent,
    );
    
    return ExampleConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            
            cacheSettings: cacheSettings,
            
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
