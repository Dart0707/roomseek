# dataconnect_generated SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
ExampleConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### ListUsers
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.listUsers().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListUsersData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listUsers();
ListUsersData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.listUsers().ref();
ref.execute();

ref.subscribe(...);
```


### ListSchedules
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.listSchedules().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListSchedulesData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listSchedules();
ListSchedulesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.listSchedules().ref();
ref.execute();

ref.subscribe(...);
```


### GetRoomAvailability
#### Required Arguments
```dart
String fromTime = ...;
String toTime = ...;
String day = ...;
ExampleConnector.instance.getRoomAvailability(
  fromTime: fromTime,
  toTime: toTime,
  day: day,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetRoomAvailabilityData, GetRoomAvailabilityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getRoomAvailability(
  fromTime: fromTime,
  toTime: toTime,
  day: day,
);
GetRoomAvailabilityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String fromTime = ...;
String toTime = ...;
String day = ...;

final ref = ExampleConnector.instance.getRoomAvailability(
  fromTime: fromTime,
  toTime: toTime,
  day: day,
).ref();
ref.execute();

ref.subscribe(...);
```


### GetUserReservations
#### Required Arguments
```dart
String userId = ...;
ExampleConnector.instance.getUserReservations(
  userId: userId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetUserReservationsData, GetUserReservationsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getUserReservations(
  userId: userId,
);
GetUserReservationsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String userId = ...;

final ref = ExampleConnector.instance.getUserReservations(
  userId: userId,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListReservations
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.listReservations().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListReservationsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listReservations();
ListReservationsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.listReservations().ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### UpsertUser
#### Required Arguments
```dart
String idNum = ...;
String name = ...;
String college = ...;
Role role = ...;
ExampleConnector.instance.upsertUser(
  idNum: idNum,
  name: name,
  college: college,
  role: role,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<UpsertUserData, UpsertUserVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.upsertUser(
  idNum: idNum,
  name: name,
  college: college,
  role: role,
);
UpsertUserData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String idNum = ...;
String name = ...;
String college = ...;
Role role = ...;

final ref = ExampleConnector.instance.upsertUser(
  idNum: idNum,
  name: name,
  college: college,
  role: role,
).ref();
ref.execute();
```


### CreateSchedule
#### Required Arguments
```dart
String roomId = ...;
String day = ...;
String fromTime = ...;
String toTime = ...;
ExampleConnector.instance.createSchedule(
  roomId: roomId,
  day: day,
  fromTime: fromTime,
  toTime: toTime,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateScheduleData, CreateScheduleVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createSchedule(
  roomId: roomId,
  day: day,
  fromTime: fromTime,
  toTime: toTime,
);
CreateScheduleData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String roomId = ...;
String day = ...;
String fromTime = ...;
String toTime = ...;

final ref = ExampleConnector.instance.createSchedule(
  roomId: roomId,
  day: day,
  fromTime: fromTime,
  toTime: toTime,
).ref();
ref.execute();
```


### CreateReservation
#### Required Arguments
```dart
String roomId = ...;
String idNum = ...;
String date = ...;
String fromTime = ...;
String toTime = ...;
String reason = ...;
ExampleConnector.instance.createReservation(
  roomId: roomId,
  idNum: idNum,
  date: date,
  fromTime: fromTime,
  toTime: toTime,
  reason: reason,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateReservationData, CreateReservationVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createReservation(
  roomId: roomId,
  idNum: idNum,
  date: date,
  fromTime: fromTime,
  toTime: toTime,
  reason: reason,
);
CreateReservationData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String roomId = ...;
String idNum = ...;
String date = ...;
String fromTime = ...;
String toTime = ...;
String reason = ...;

final ref = ExampleConnector.instance.createReservation(
  roomId: roomId,
  idNum: idNum,
  date: date,
  fromTime: fromTime,
  toTime: toTime,
  reason: reason,
).ref();
ref.execute();
```


### CreateRoom
#### Required Arguments
```dart
String roomNumber = ...;
String building = ...;
int floor = ...;
ExampleConnector.instance.createRoom(
  roomNumber: roomNumber,
  building: building,
  floor: floor,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateRoomData, CreateRoomVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createRoom(
  roomNumber: roomNumber,
  building: building,
  floor: floor,
);
CreateRoomData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String roomNumber = ...;
String building = ...;
int floor = ...;

final ref = ExampleConnector.instance.createRoom(
  roomNumber: roomNumber,
  building: building,
  floor: floor,
).ref();
ref.execute();
```

