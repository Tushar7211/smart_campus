<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireAuth();

$db = getDB();

// Total energy this week
$energy = $db->query("SELECT SUM(energy_kwh) as total FROM usage_logs WHERE logged_at > NOW()-INTERVAL 7 DAY")->fetch_assoc();
$totalKwh = round($energy['total'] ?? 0, 2);

// Water this week
$water = $db->query("SELECT SUM(water_liters) as total FROM usage_logs WHERE logged_at > NOW()-INTERVAL 7 DAY")->fetch_assoc();
$totalWater = round($water['total'] ?? 0, 2);

// Most wasteful rooms
$wasteful = $db->query("
    SELECT r.name, SUM(ul.energy_kwh) as kwh
    FROM usage_logs ul
    JOIN rooms r ON ul.room_id = r.id
    WHERE ul.logged_at > NOW()-INTERVAL 7 DAY
    GROUP BY ul.room_id
    ORDER BY kwh DESC
    LIMIT 5
")->fetch_all(MYSQLI_ASSOC);

// Active alerts count
$alertCount = $db->query("SELECT COUNT(*) as cnt FROM alerts WHERE is_resolved=0")->fetch_assoc()['cnt'];

// Maintenance open count
$maintCount = $db->query("SELECT COUNT(*) as cnt FROM maintenance WHERE status!='Resolved'")->fetch_assoc()['cnt'];

// Rooms in wastage
$wastageCount = $db->query("SELECT COUNT(*) as cnt FROM rooms WHERE health_status='Wastage'")->fetch_assoc()['cnt'];

// Efficiency score (simple formula)
$totalRooms = $db->query("SELECT COUNT(*) as cnt FROM rooms")->fetch_assoc()['cnt'];
$healthyRooms = $db->query("SELECT COUNT(*) as cnt FROM rooms WHERE health_status='Normal'")->fetch_assoc()['cnt'];
$efficiencyScore = $totalRooms > 0 ? round(($healthyRooms / $totalRooms) * 100) : 0;

// CO2 saved estimate (baseline vs actual, simplified)
$co2Saved   = round($totalKwh * 0.82 * 0.3, 2); // 0.82 kg/kWh, assume 30% saved
$energySaved = round($totalKwh * 0.3, 2);

// Device status summary
$devSummary = $db->query("SELECT status, COUNT(*) as cnt FROM devices GROUP BY status")->fetch_all(MYSQLI_ASSOC);

echo json_encode([
    'success'        => true,
    'total_kwh'      => $totalKwh,
    'total_water_l'  => $totalWater,
    'energy_saved_kwh'=> $energySaved,
    'co2_saved_kg'   => $co2Saved,
    'efficiency_score'=> $efficiencyScore,
    'active_alerts'  => $alertCount,
    'open_maintenance'=> $maintCount,
    'wastage_rooms'  => $wastageCount,
    'total_rooms'    => $totalRooms,
    'wasteful_rooms' => $wasteful,
    'device_summary' => $devSummary,
]);
