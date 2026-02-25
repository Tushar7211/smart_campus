<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireRole('admin');

/**
 * Rule Evaluation Engine
 * Scans rooms/devices and generates alerts + maintenance tickets automatically.
 */

$db = getDB();
$generated = [];

$rooms = $db->query('SELECT r.*, 
    (SELECT COUNT(*) FROM devices d WHERE d.room_id=r.id AND d.status="ON") as devices_on
    FROM rooms r')->fetch_all(MYSQLI_ASSOC);

$hour    = (int) date('H');
$weekday = (int) date('N'); // 1=Mon..7=Sun
$isWorkingHours = ($hour >= 8 && $hour < 20);
$isWeekend      = ($weekday >= 6);

foreach ($rooms as $room) {
    $rid  = $room['id'];
    $name = $room['name'];

    // Rule 1: Idle Room Wastage
    if ($room['occupancy'] == 0 && $room['devices_on'] > 0) {
        // Check if alert already exists (unresolved)
        $chk = $db->prepare("SELECT id FROM alerts WHERE room_id=? AND type='idle_wastage' AND is_resolved=0");
        $chk->bind_param('i', $rid);
        $chk->execute();
        if ($chk->get_result()->num_rows === 0) {
            $msg  = "$name: Devices ON with zero occupancy — energy wastage detected.";
            $ins  = $db->prepare("INSERT INTO alerts (room_id,message,severity,type) VALUES (?,'$msg','high','idle_wastage')");
            $ins->bind_param('i', $rid);
            $ins->execute();
            $aid  = $db->insert_id;
            // Auto-create maintenance ticket
            $mst  = $db->prepare("INSERT INTO maintenance (room_id,issue,priority,alert_id) VALUES (?,'Idle room with active devices — auto-flagged by rule engine.','High',?)");
            $mst->bind_param('ii', $rid, $aid);
            $mst->execute();
            $generated[] = ['rule' => 'idle_wastage', 'room' => $name, 'alert_id' => $aid];
        }
    }

    // Rule 2: After-hours device usage
    if (!$isWorkingHours && $room['devices_on'] > 0 && $room['occupancy'] > 0) {
        $chk = $db->prepare("SELECT id FROM alerts WHERE room_id=? AND type='after_hours' AND is_resolved=0");
        $chk->bind_param('i', $rid);
        $chk->execute();
        if ($chk->get_result()->num_rows === 0) {
            $msg = "$name: Occupancy and active devices detected outside working hours.";
            $ins = $db->prepare("INSERT INTO alerts (room_id,message,severity,type) VALUES (?,'$msg','medium','after_hours')");
            $ins->bind_param('i', $rid);
            $ins->execute();
            $generated[] = ['rule' => 'after_hours', 'room' => $name];
        }
    }

    // Rule 3: Weekend activity warning
    if ($isWeekend && $room['occupancy'] > 0) {
        $chk = $db->prepare("SELECT id FROM alerts WHERE room_id=? AND type='weekend_activity' AND is_resolved=0");
        $chk->bind_param('i', $rid);
        $chk->execute();
        if ($chk->get_result()->num_rows === 0) {
            $msg = "$name: Unexpected occupancy detected on weekend.";
            $ins = $db->prepare("INSERT INTO alerts (room_id,message,severity,type) VALUES (?,'$msg','low','weekend_activity')");
            $ins->bind_param('i', $rid);
            $ins->execute();
            $generated[] = ['rule' => 'weekend_activity', 'room' => $name];
        }
    }

    // Rule 4: Energy spike detection (> 40 kWh in last 24h)
    $spike = $db->prepare("SELECT SUM(energy_kwh) as total FROM usage_logs WHERE room_id=? AND logged_at > NOW()-INTERVAL 24 HOUR");
    $spike->bind_param('i', $rid);
    $spike->execute();
    $total = $spike->get_result()->fetch_assoc()['total'] ?? 0;
    if ($total > 40) {
        $chk = $db->prepare("SELECT id FROM alerts WHERE room_id=? AND type='energy_spike' AND is_resolved=0");
        $chk->bind_param('i', $rid);
        $chk->execute();
        if ($chk->get_result()->num_rows === 0) {
            $msg = "$name: Abnormal energy spike — {$total} kWh in last 24 hours.";
            $ins = $db->prepare("INSERT INTO alerts (room_id,message,severity,type) VALUES (?,'$msg','critical','energy_spike')");
            $ins->bind_param('i', $rid);
            $ins->execute();
            $generated[] = ['rule' => 'energy_spike', 'room' => $name, 'kwh' => $total];
        }
    }
}

echo json_encode([
    'success'   => true,
    'evaluated' => count($rooms),
    'generated' => $generated,
    'timestamp' => date('Y-m-d H:i:s'),
    'context'   => ['working_hours' => $isWorkingHours, 'weekend' => $isWeekend, 'hour' => $hour]
]);
