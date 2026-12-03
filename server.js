require("dotenv").config();

const jwt = require("jsonwebtoken");
const express = require("express");
const cors = require("cors");
const bcrypt = require("bcrypt");

const {
    initializeApp,
    applicationDefault,
    cert,
} = require("firebase-admin/app");
const { getDataConnect } = require("firebase-admin/data-connect");

const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT;

if (process.env.VERCEL && !serviceAccountJson) {
    throw new Error("FIREBASE_SERVICE_ACCOUNT must be configured on Vercel.");
}

const firebaseCredential = serviceAccountJson
    ? cert(JSON.parse(serviceAccountJson))
    : applicationDefault();

// Initialize Firebase
const app = initializeApp({
    credential: firebaseCredential,
    projectId: "roomseek-233b5",
});

// Connect to Firebase Data Connect
const dc = getDataConnect(
    {
        serviceId: "appdevroomseek",
        location: "asia-southeast1",
    },
    app
);

// Initialize Express
const server = express();

server.use(cors());
server.use(express.json());

// Test endpoint
server.get("/", (req, res) => {
    res.json({
        message: "RoomSeek API is running!",
    });
});

// Get all users
server.get("/api/users", async (req, res) => {
    try {
        const result = await dc.executeGraphqlRead(`
        query {
            users {
            idNum
            name
            college
            role
            }
        }
        `);

        res.json(result.data);

    } catch (error) {
        console.error("User retrieval failed:", error);
        res.status(500).json({
            message: "Failed to retrieve users",
        });
    }
});


// Get all rooms
server.get("/api/rooms", async (req, res) => {
    try {
        const result = await dc.executeGraphqlRead(`
                query {
                    rooms {
                        roomId
                        roomNumber
                        building
                        floor
                    }
                }
            `);

        res.json(result.data);

    } catch (error) {
        console.error("Room retrieval failed:", error);

        res.status(500).json({
            message: "Failed to retrieve rooms."
        });
    }
});


// Create a new room
server.post("/api/rooms", async (req, res) => {
    try {
        const { roomNumber, building, floor } = req.body;

        if (!roomNumber || !building || floor == null) {
            return res.status(400).json({
                message: "Please provide all room details."
            });
        }

        // Check if room already exists
        const existingRoom = await dc.executeGraphqlRead(`
                query FindRoom($roomNumber: String!) {
                    rooms(where: {
                        roomNumber: { eq: $roomNumber }
                    }) {
                        roomId
                    }
                }
            `, {
            variables: { roomNumber }
        });

        if (existingRoom.data?.rooms?.length > 0) {
            return res.status(409).json({
                message: "Room already exists."
            });
        }

        const mutation = `
                mutation CreateRoom(
                    $roomNumber: String!
                    $building: String!
                    $floor: Int!
                ) {
                    room_insert(data: {
                        roomNumber: $roomNumber
                        building: $building
                        floor: $floor
                    })
                }
            `;

        await dc.executeGraphql(mutation, {
            variables: {
                roomNumber: roomNumber.trim(),
                building: building.trim(),
                floor: Number(floor)
            }
        });

        res.status(201).json({
            message: "Room created successfully!",
            room: {
                roomNumber: roomNumber.trim(),
                building: building.trim(),
                floor: Number(floor)
            }
        });

    } catch (error) {
        console.error("Room creation failed:", error);

        res.status(500).json({
            message: "Failed to create room."
        });
    }
});


// Check room availability based on selected date and time
server.get("/api/rooms/availability", async (req, res) => {
    try {
        const { fromTime, toTime, date } = req.query;

        if (!fromTime || !toTime || !date) {
            return res.status(400).json({
                message: "Please provide fromTime, toTime, and date."
            });
        }

        // Validate date format
        if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
            return res.status(400).json({
                message: "Invalid date format. Use YYYY-MM-DD."
            });
        }

        const dateRegex = /^\d{4}-\d{2}-\d{2}$/;

        if (!dateRegex.test(date)) {
            return res.status(400).json({
                message: "Invalid reservation date format. Use YYYY-MM-DD."
            });
        }

        const selectedDate = new Date(`${date}T00:00:00Z`);

        if (
            Number.isNaN(selectedDate.getTime()) ||
            selectedDate.toISOString().slice(0, 10) !== date
        ) {
            return res.status(400).json({
                message: "Invalid reservation date."
            });
        }

        // Automatically determine weekday
        const day = selectedDate.toLocaleDateString("en-US", {
            weekday: "long",
            timeZone: "UTC"
        });

        // Convert 12-hour time to minutes
        const toMinutes = (time) => {
            if (typeof time !== "string") return null;

            const match = time.trim().match(
                /^(\d{1,2}):(\d{2})\s*(AM|PM)$/i
            );

            if (!match) return null;

            let hours = Number(match[1]);
            const minutes = Number(match[2]);
            const period = match[3].toUpperCase();

            if (
                hours < 1 ||
                hours > 12 ||
                minutes < 0 ||
                minutes > 59
            ) {
                return null;
            }

            if (period === "PM" && hours !== 12) {
                hours += 12;
            } else if (period === "AM" && hours === 12) {
                hours = 0;
            }

            return hours * 60 + minutes;
        };

        const selectedStart = toMinutes(fromTime);
        const selectedEnd = toMinutes(toTime);

        if (
            selectedStart === null ||
            selectedEnd === null ||
            selectedStart >= selectedEnd
        ) {
            return res.status(400).json({
                message: "Please provide valid start and end times."
            });
        }

        // Retrieve rooms
        const roomsResult = await dc.executeGraphqlRead(`
                query {
                    rooms {
                        roomId
                        roomNumber
                        building
                        floor
                    }
                }
            `);

        // Retrieve regular room schedules
        const schedulesResult = await dc.executeGraphqlRead(`
                query {
                    schedules {
                        schedId
                        roomId
                        day
                        fromTime
                        toTime
                    }
                }
            `);

        // Retrieve existing reservations
        const reservationsResult = await dc.executeGraphqlRead(`
                query {
                    reservations {
                        reservationId
                        roomId
                        date
                        fromTime
                        toTime
                        status
                    }
                }
            `);

        const rooms = roomsResult.data?.rooms || [];
        const schedules = schedulesResult.data?.schedules || [];
        const reservations = reservationsResult.data?.reservations || [];

        // Shortest free piece worth showing, in minutes (smaller leftovers are hidden)
        const MIN_SLOT_MINUTES = 30;

        // Turn minutes since midnight back into "h:mm AM/PM"
        const toTimeText = (totalMinutes) => {
            const hours24 = Math.floor(totalMinutes / 60);
            const minutes = totalMinutes % 60;
            const period = hours24 >= 12 ? "PM" : "AM";
            const hours12 = hours24 % 12 === 0 ? 12 : hours24 % 12;

            return `${hours12}:${String(minutes).padStart(2, "0")} ${period}`;
        };

        // Check each room (wide search: one result per free piece of time)
        const availableRooms = [];

        rooms.forEach((room) => {

            // Find schedules for this room and weekday
            const roomSchedules = schedules.filter(
                (schedule) =>
                    schedule.roomId === room.roomId &&
                    schedule.day.toLowerCase() === day.toLowerCase()
            );

            // Keep only the blocks that fit INSIDE the searched time // Change something here therd
            const blocksInsideSearch = roomSchedules
                .map((schedule) => {
                    const blockStart = toMinutes(schedule.fromTime);
                    const blockEnd = toMinutes(schedule.toTime);

                    if (blockStart === null || blockEnd === null) {
                        return null;
                    }

                    // Restrict the schedule to the selected search period
                    const start = Math.max(blockStart, selectedStart);
                    const end = Math.min(blockEnd, selectedEnd);

                    // Ignore schedules that don't overlap the search period
                    if (start >= end) {
                        return null;
                    }

                    return {
                        schedule,
                        start,
                        end
                    };
                })
                .filter(Boolean);

            // Bookings for this room on this date that still hold the room
            const roomReservations = reservations.filter(
                (reservation) =>
                    reservation.roomId === room.roomId &&
                    reservation.date === date &&
                    ["PENDING", "APPROVED"].includes(reservation.status)
            );

            const freeSlots = [];

            blocksInsideSearch.forEach(({ schedule, start, end }) => { // Changes also here therd

                let pieces = [
                    {
                        start,
                        end
                    }
                ];

                // ...then cut out every booking that overlaps it
                roomReservations.forEach((reservation) => {
                    const bookedStart = toMinutes(reservation.fromTime);
                    const bookedEnd = toMinutes(reservation.toTime);

                    if (bookedStart === null || bookedEnd === null) {
                        return;
                    }

                    const nextPieces = [];

                    pieces.forEach((piece) => {
                        // No overlap: keep the piece as it is
                        if (bookedEnd <= piece.start || bookedStart >= piece.end) {
                            nextPieces.push(piece);
                            return;
                        }

                        // Free time before the booking
                        if (bookedStart > piece.start) {
                            nextPieces.push({ start: piece.start, end: bookedStart });
                        }

                        // Free time after the booking
                        if (bookedEnd < piece.end) {
                            nextPieces.push({ start: bookedEnd, end: piece.end });
                        }
                    });

                    pieces = nextPieces;
                });

                // Keep only pieces long enough to be useful
                pieces
                    .filter((piece) => piece.end - piece.start >= MIN_SLOT_MINUTES)
                    .forEach((piece) => {
                        freeSlots.push({
                            schedId: schedule.schedId,
                            day: schedule.day,
                            fromTime: toTimeText(piece.start),
                            toTime: toTimeText(piece.end)
                        });
                    });
            });

            // Earliest slot first
            freeSlots.sort(
                (a, b) => toMinutes(a.fromTime) - toMinutes(b.fromTime)
            );

            // No free time: keep the room once, marked occupied (the screen hides these)
            if (freeSlots.length === 0) {
                availableRooms.push({
                    ...room,
                    isOccupied: true,
                    schedules: roomSchedules
                });
                return;
            }

            // One result per free piece, so a room can appear more than once
            freeSlots.forEach((slot) => {
                availableRooms.push({
                    ...room,
                    isOccupied: false,
                    schedId: slot.schedId,
                    fromTime: slot.fromTime,
                    toTime: slot.toTime,
                    schedules: [slot]
                });
            });
        });

        //End of Wide Search 

        res.json({
            rooms: availableRooms
        });

    } catch (error) {
        console.error("Room availability retrieval failed:", error);

        res.status(500).json({
            message: "Failed to retrieve room availability."
        });
    }
});


// Delete a room schedule
server.delete("/api/schedules/:schedId", async (req, res) => {
    try {
        const { schedId } = req.params;

        const mutation = `
                mutation DeleteSchedule($schedId: String!) {
                    schedule_delete(key: { schedId: $schedId })
                }
            `;

        await dc.executeGraphql(mutation, {
            variables: { schedId }
        });

        res.json({
            message: "Schedule deleted successfully!",
            schedId
        });

    } catch (error) {
        console.error("Schedule deletion failed:", error);

        res.status(500).json({
            message: "Failed to delete schedule."
        });
    }
});


// Get all room schedules with room details
server.get("/api/schedules", async (req, res) => {
    try {
        const result = await dc.executeGraphqlRead(`
                query {
                    schedules {
                        schedId
                        roomId
                        roomInfo {
                            roomNumber
                            building
                            floor
                        }
                        day
                        fromTime
                        toTime
                    }
                }
            `);

        res.json(result.data);

    } catch (error) {
        console.error("Schedule retrieval failed:", error);

        res.status(500).json({
            message: "Failed to retrieve room schedules"
        });
    }
});

// Create a new room schedule
server.post("/api/schedules", async (req, res) => {
    try {
        const { roomId, day, fromTime, toTime } = req.body;

        if (!roomId || !day || !fromTime || !toTime) {
            return res.status(400).json({
                message: "Please provide all schedule details."
            });
        }

        // Verify that the room exists
        const roomResult = await dc.executeGraphqlRead(`
                query FindRoom($roomId: String!) {
                    rooms(where: {
                        roomId: { eq: $roomId }
                    }) {
                        roomId
                        roomNumber
                        building
                        floor
                    }
                }
            `, {
            variables: { roomId }
        });

        const room = roomResult.data.rooms[0];

        if (!room) {
            return res.status(404).json({
                message: "Room not found."
            });
        }

        const mutation = `
                mutation CreateSchedule(
                    $roomId: String!
                    $day: String!
                    $fromTime: String!
                    $toTime: String!
                ) {
                    schedule_insert(data: {
                        roomId: $roomId
                        day: $day
                        fromTime: $fromTime
                        toTime: $toTime
                    })
                }
            `;

        await dc.executeGraphql(mutation, {
            variables: {
                roomId,
                day,
                fromTime,
                toTime
            }
        });

        res.status(201).json({
            message: "Schedule created successfully!",
            schedule: {
                room,
                day,
                fromTime,
                toTime
            }
        });

    } catch (error) {
        console.error("Schedule creation failed:", error);

        res.status(500).json({
            message: "Failed to create schedule."
        });
    }
});

// UPDATE SCHEDULE
server.put("/api/schedules/:schedId", async (req, res) => {
    try {
        const { schedId } = req.params;
        const { roomId, day, fromTime, toTime } = req.body;

        const mutation = `
        mutation UpdateSchedule(
            $schedId: String!,
            $roomId: String!,
            $day: String!,
            $fromTime: String!,
            $toTime: String!
        ) {
            schedule_update(
            key: { schedId: $schedId },
            data: {
                roomId: $roomId,
                day: $day,
                fromTime: $fromTime,
                toTime: $toTime
            }
            )
        }
        `;

        await dc.executeGraphql(mutation, {
            variables: { schedId, roomId, day, fromTime, toTime }
        });

        res.json({ message: "Schedule updated successfully!" });
    } catch (error) {
        console.error("Update schedule error:", error);
        res.status(500).json({ message: "Failed to update schedule." });
    }
});


server.post("/api/register", async (req, res) => {
    try {
        const { idNum, name, college, email, password } = req.body;

        // Validate required fields
        if (!idNum || !name || !college || !email || !password) {
            return res.status(400).json({
                message: "All fields are required."
            });
        }

        if (password.length < 8) {
            return res.status(400).json({
                message: "Password must be at least 8 characters."
            });
        }

        const normalizedEmail = email.trim().toLowerCase();

        // Hash password
        const passwordHash = await bcrypt.hash(password, 12);

        // Create user in Firebase Data Connect
        const mutation = `
        mutation RegisterUser(
            $idNum: String!,
            $name: String!,
            $college: String!,
            $email: String!,
            $passwordHash: String!
        ) {
            user_insert(data: {
            idNum: $idNum,
            name: $name,
            college: $college,
            email: $email,
            passwordHash: $passwordHash,
            role: STUDENT
            })
        }
        `;

        await dc.executeGraphql(mutation, {
            variables: {
                idNum: idNum.trim(),
                name: name.trim(),
                college: college.trim(),
                email: normalizedEmail,
                passwordHash
            }
        });

        res.status(201).json({
            message: "Account created successfully!",
            user: {
                idNum: idNum.trim(),
                name: name.trim(),
                college: college.trim(),
                email: normalizedEmail,
                role: "STUDENT"
            }
        });

    } catch (error) {
        console.error("Registration error:", error);

        const errorMessage = String(error.message || "").toLowerCase();

        if (
            errorMessage.includes("unique") ||
            errorMessage.includes("duplicate") ||
            errorMessage.includes("already_exists")
        ) {
            return res.status(409).json({
                message: "Student ID or email is already registered."
            });
        }

        res.status(500).json({
            message: "Registration failed. Please try again."
        });
    }
});


// Login endpoint
server.post("/api/login", async (req, res) => {
    try {
        const { email, password } = req.body;

        // Validate input
        if (!email || !password) {
            return res.status(400).json({
                message: "Email and password are required."
            });
        }

        if (!process.env.JWT_SECRET) {
            throw new Error("JWT_SECRET is not configured.");
        }

        const normalizedEmail = email.trim().toLowerCase();

        // Find user by email
        const query = `
        query FindUserByEmail($email: String!) {
            users(where: { email: { eq: $email } }) {
            idNum
            name
            college
            email
            passwordHash
            role
            }
        }
        `;

        const result = await dc.executeGraphqlRead(query, {
            variables: {
                email: normalizedEmail
            }
        });

        const users = result.data?.users || [];
        const user = users[0];

        // Check account and password
        if (!user || !user.passwordHash) {
            return res.status(401).json({
                message: "Invalid email or password."
            });
        }

        const passwordMatches = await bcrypt.compare(
            password,
            user.passwordHash
        );

        if (!passwordMatches) {
            return res.status(401).json({
                message: "Invalid email or password."
            });
        }

        // Generate login token
        const token = jwt.sign(
            {
                idNum: user.idNum,
                role: user.role
            },
            process.env.JWT_SECRET,
            {
                expiresIn: process.env.JWT_EXPIRES_IN || "1d"
            }
        );

        // Return account details without password hash
        res.json({
            message: "Login successful!",
            token,
            user: {
                idNum: user.idNum,
                name: user.name,
                college: user.college,
                email: user.email,
                role: user.role
            }
        });

    } catch (error) {
        console.error("Login error:", error);

        res.status(500).json({
            message: "Login failed. Please try again."
        });
    }
});


// Get all reservations belonging to a specific user
server.get("/api/reservations/user/:idNum", async (req, res) => {
    try {
        const { idNum } = req.params;

        if (!idNum || !idNum.trim()) {
            return res.status(400).json({
                message: "Student ID is required."
            });
        }

        const result = await dc.executeGraphqlRead(`
            query GetUserReservations($idNum: String!) {
                reservations(where: {
                    idNum: { eq: $idNum }
                }) {
                    reservationId

                    roomId
                    roomInfo {
                        roomNumber
                        building
                        floor
                    }

                    idNum
                    date
                    fromTime
                    toTime
                    reason
                    status
                    createdAt
                }
            }
        `, {
            variables: { idNum: idNum.trim() }
        });

        res.json({
            reservations: result.data?.reservations || []
        });

    } catch (error) {
        console.error("User reservation retrieval failed:", error);

        res.status(500).json({
            message: "Failed to retrieve your reservations."
        });
    }
});



// Get all reservations with requestor and room details
server.get("/api/reservations", async (req, res) => {
    try {
        const result = await dc.executeGraphqlRead(`
                query {
                    reservations {
                        reservationId

                        roomId
                        roomInfo {
                            roomNumber
                            building
                            floor
                        }

                        idNum
                        userInfo {
                            name
                            email
                            college
                        }

                        date
                        fromTime
                        toTime
                        reason
                        status
                        createdAt
                    }
                }
            `);

        res.json(result.data);

    } catch (error) {
        console.error("Reservation retrieval failed:", error);

        res.status(500).json({
            message: "Failed to retrieve reservations."
        });
    }
});

// Approve or reject a reservation
server.put("/api/reservations/:reservationId/status", async (req, res) => {
    try {
        const { reservationId } = req.params;
        const { status } = req.body;

        // Only allow APPROVED or REJECTED
        if (!["APPROVED", "REJECTED"].includes(status)) {
            return res.status(400).json({
                message: "Invalid status. Use APPROVED or REJECTED."
            });
        }

        if (!reservationId) {
            return res.status(400).json({
                message: "Reservation ID is required."
            });
        }

        // Check if reservation exists
        const existingResult = await dc.executeGraphqlRead(`
                query FindReservation($reservationId: String!) {
                    reservations(where: {
                        reservationId: { eq: $reservationId }
                    }) {
                        reservationId
                        status
                    }
                }
            `, {
            variables: { reservationId }
        });

        const reservation = existingResult.data?.reservations?.[0];

        if (!reservation) {
            return res.status(404).json({
                message: "Reservation not found."
            });
        }

        // Only pending reservations can be processed
        if (reservation.status !== "PENDING") {
            return res.status(409).json({
                message: "This reservation has already been processed."
            });
        }

        // Update reservation status
        const mutation = `
                mutation UpdateReservationStatus(
                    $reservationId: String!
                    $status: ReservationStatus!
                ) {
                    reservation_update(
                        key: { reservationId: $reservationId }
                        data: { status: $status }
                    )
                }
            `;

        await dc.executeGraphql(mutation, {
            variables: {
                reservationId,
                status
            }
        });

        return res.json({
            message: `Reservation ${status.toLowerCase()} successfully!`,
            reservationId,
            status
        });

    } catch (error) {
        console.error("Reservation status update failed:", error);

        res.status(500).json({
            message: "Failed to update reservation status."
        });
    }
});

// Create a reservation request
server.post("/api/reservations", async (req, res) => {
    try {
        const {
            roomId,
            idNum,
            date,
            fromTime,
            toTime,
            reason
        } = req.body;

        console.log("Received date:", date);
        console.log("Date type:", typeof date);
        console.log("Parsed date:", new Date(`${date}T00:00:00Z`));
        console.log("ISO date:", new Date(`${date}T00:00:00Z`).toISOString());

        // Validate required fields
        if (
            !roomId ||
            !idNum ||
            !date ||
            !fromTime ||
            !toTime ||
            !reason?.trim()
        ) {
            return res.status(400).json({
                message: "Please provide all reservation details."
            });
        }

        // Validate date format: YYYY-MM-DD
        if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
            return res.status(400).json({
                message: "Invalid date format. Use YYYY-MM-DD."
            });
        }

        const selectedDate = new Date(`${date}T00:00:00Z`);

        console.log("Selected date:", selectedDate);
        console.log("Selected date ISO:", selectedDate.toISOString().slice(0, 10));
        console.log("Original date:", date);
        console.log("Comparison:", selectedDate.toISOString().slice(0, 10) === date);


        if (
            Number.isNaN(selectedDate.getTime()) ||
            selectedDate.toISOString().slice(0, 10) !== date
        ) {
            return res.status(400).json({
                message: "Invalid reservation date."
            });
        }


        // Convert 12-hour time to minutes
        const toMinutes = (time) => {
            const match = time.trim().match(
                /^(\d{1,2}):(\d{2})\s*(AM|PM)$/i
            );

            if (!match) return null;

            let hours = Number(match[1]);
            const minutes = Number(match[2]);
            const period = match[3].toUpperCase();

            if (
                hours < 1 ||
                hours > 12 ||
                minutes < 0 ||
                minutes > 59
            ) {
                return null;
            }

            if (period === "PM" && hours !== 12) {
                hours += 12;
            } else if (period === "AM" && hours === 12) {
                hours = 0;
            }

            return hours * 60 + minutes;
        };

        const selectedStart = toMinutes(fromTime);
        const selectedEnd = toMinutes(toTime);

        if (
            selectedStart === null ||
            selectedEnd === null ||
            selectedStart >= selectedEnd
        ) {
            return res.status(400).json({
                message: "Please provide valid start and end times."
            });
        }

        // Check if room exists
        const roomResult = await dc.executeGraphqlRead(`
                query FindRoom($roomId: String!) {
                    rooms(where: {
                        roomId: { eq: $roomId }
                    }) {
                        roomId
                        roomNumber
                        building
                    }
                }
            `, {
            variables: { roomId }
        });

        if (!roomResult.data?.rooms?.length) {
            return res.status(404).json({
                message: "Room not found."
            });
        }

        // Check if student exists
        const userResult = await dc.executeGraphqlRead(`
                query FindUser($idNum: String!) {
                    users(where: {
                        idNum: { eq: $idNum }
                    }) {
                        idNum
                    }
                }
            `, {
            variables: { idNum }
        });

        if (!userResult.data?.users?.length) {
            return res.status(404).json({
                message: "Student account not found."
            });
        }

        // Determine weekday of reservation
        const day = selectedDate.toLocaleDateString("en-US", {
            weekday: "long"
        });

        // Retrieve room schedules
        const schedulesResult = await dc.executeGraphqlRead(`
                query {
                    schedules {
                        roomId
                        day
                        fromTime
                        toTime
                    }
                }
            `);

        const schedules = schedulesResult.data?.schedules || [];

        // Verify requested time is within room availability
        const hasValidSchedule = schedules.some((schedule) => {
            if (
                schedule.roomId !== roomId ||
                schedule.day.toLowerCase() !== day.toLowerCase()
            ) {
                return false;
            }

            const scheduleStart = toMinutes(schedule.fromTime);
            const scheduleEnd = toMinutes(schedule.toTime);

            return (
                scheduleStart !== null &&
                scheduleEnd !== null &&
                scheduleStart <= selectedStart &&
                scheduleEnd >= selectedEnd
            );
        });

        if (!hasValidSchedule) {
            return res.status(409).json({
                message: "The selected room is not available during this time."
            });
        }

        // Retrieve existing reservations
        const reservationsResult = await dc.executeGraphqlRead(`
                query {
                    reservations {
                        reservationId
                        roomId
                        date
                        fromTime
                        toTime
                        status
                    }
                }
            `);

        const reservations = reservationsResult.data?.reservations || [];

        // Check overlapping PENDING or APPROVED reservations
        const hasConflict = reservations.some((reservation) => {
            if (
                reservation.roomId !== roomId ||
                reservation.date !== date ||
                !["PENDING", "APPROVED"].includes(reservation.status)
            ) {
                return false;
            }

            const existingStart = toMinutes(reservation.fromTime);
            const existingEnd = toMinutes(reservation.toTime);

            if (
                existingStart === null ||
                existingEnd === null
            ) {
                return false;
            }

            return (
                selectedStart < existingEnd &&
                selectedEnd > existingStart
            );
        });

        if (hasConflict) {
            return res.status(409).json({
                message: "This room has already been requested or reserved during that time."
            });
        }


        // Create reservation with PENDING status
        const mutation = `
                mutation CreateReservation(
                    $roomId: String!
                    $idNum: String!
                    $date: String!
                    $fromTime: String!
                    $toTime: String!
                    $reason: String!
                ) {
                    reservation_insert(data: {
                        roomId: $roomId
                        idNum: $idNum
                        date: $date
                        fromTime: $fromTime
                        toTime: $toTime
                        reason: $reason
                        status: PENDING
                    })
                }
            `;

        await dc.executeGraphql(mutation, {
            variables: {
                roomId,
                idNum,
                date,
                fromTime,
                toTime,
                reason: reason.trim()
            }
        });

        return res.status(201).json({
            message: "Reservation request submitted successfully!",
            reservation: {
                roomId,
                idNum,
                date,
                fromTime,
                toTime,
                reason: reason.trim(),
                status: "PENDING"
            }
        });


    } catch (error) {
        console.error("Reservation creation failed:", error);

        res.status(500).json({
            message: "Failed to create reservation."
        });
    }
});


// Start server
const PORT = process.env.PORT || 5000;

server.listen(PORT, () => {
    console.log(`RoomSeek API running on port ${PORT}`);
});
