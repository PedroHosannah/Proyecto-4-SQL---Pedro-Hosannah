-- Proyecto 4: SQL
-- Base de datos: Demo PostgreSQL - Bookings
-- Autor: Pedro Hosannah
-- Archivo: IntroBBDD.sql


-- 1. Vuelos que figuran con status On Time.
SELECT
    flight_id,
    route_no,
    status
FROM bookings.flights
WHERE status = 'On Time'
ORDER BY flight_id;


-- 2. Reservas con cantidad total mayor a 1.000.000.
SELECT *
FROM bookings.bookings
WHERE total_amount > 1000000
ORDER BY total_amount DESC;


-- 3. Datos de los modelos de aviones disponibles.
SELECT *
FROM bookings.airplanes_data;


-- 4. Identificadores de vuelo que han volado con un Boeing 737.
SELECT
    f.flight_id,
    f.route_no,
    a.airplane_code,
    a.model ->> 'en' AS airplane_model
FROM bookings.flights AS f
INNER JOIN bookings.routes AS r
    ON f.route_no = r.route_no
    AND f.scheduled_departure <@ r.validity
INNER JOIN bookings.airplanes_data AS a
    ON r.airplane_code = a.airplane_code
WHERE a.model ->> 'en' ILIKE '%Boeing 737%'
ORDER BY f.flight_id;


-- 5. Información detallada de los tickets de personas llamadas Irina.
SELECT
    t.ticket_no,
    t.book_ref,
    b.book_date,
    b.total_amount,
    t.passenger_id,
    t.passenger_name,
    t.outbound,
    s.flight_id,
    s.fare_conditions,
    s.price,
    f.route_no,
    f.status
FROM bookings.tickets AS t
INNER JOIN bookings.bookings AS b
    ON t.book_ref = b.book_ref
LEFT JOIN bookings.segments AS s
    ON t.ticket_no = s.ticket_no
LEFT JOIN bookings.flights AS f
    ON s.flight_id = f.flight_id
WHERE t.passenger_name ILIKE 'Irina%'
ORDER BY t.passenger_name, t.ticket_no;


-- 6. Ciudades con más de un aeropuerto.
SELECT
    city,
    COUNT(*) AS number_of_airports
FROM bookings.airports
GROUP BY city
HAVING COUNT(*) > 1
ORDER BY number_of_airports DESC, city;


-- 7. Número de vuelos por modelo de avión.
SELECT
    a.model ->> 'en' AS airplane_model,
    COUNT(f.flight_id) AS number_of_flights
FROM bookings.flights AS f
INNER JOIN bookings.routes AS r
    ON f.route_no = r.route_no
    AND f.scheduled_departure <@ r.validity
INNER JOIN bookings.airplanes_data AS a
    ON r.airplane_code = a.airplane_code
GROUP BY a.model ->> 'en'
ORDER BY number_of_flights DESC;


-- 8. Reservas con más de un billete.
SELECT
    b.book_ref,
    b.book_date,
    b.total_amount,
    COUNT(t.ticket_no) AS number_of_tickets
FROM bookings.bookings AS b
INNER JOIN bookings.tickets AS t
    ON b.book_ref = t.book_ref
GROUP BY
    b.book_ref,
    b.book_date,
    b.total_amount
HAVING COUNT(t.ticket_no) > 1
ORDER BY number_of_tickets DESC, b.book_ref;


-- 9. Vuelos con retraso de salida superior a una hora.
SELECT
    flight_id,
    route_no,
    scheduled_departure,
    actual_departure,
    actual_departure - scheduled_departure AS departure_delay,
    status
FROM bookings.flights
WHERE actual_departure IS NOT NULL
  AND actual_departure - scheduled_departure > INTERVAL '1 hour'
ORDER BY departure_delay DESC;