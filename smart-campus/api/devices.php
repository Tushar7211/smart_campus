<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireAuth();

$db     = getDB();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $room_id = intval($_GET['room_id'] ?? 0);
    if ($room_id) {
        $stmt = $db->prepare('SELECT * FROM devices WHERE room_id = ?');
        $stmt->bind_param('i', $room_id);
    } else {
        $stmt = $db->prepare('SELECT d.*, r.name as room_name FROM devices d JOIN rooms r ON d.room_id=r.id ORDER BY d.room_id');
    }
    $stmt->execute();
    echo json_encode(['success' => true, 'devices' => $stmt->get_result()->fetch_all(MYSQLI_ASSOC)]);

} elseif ($method === 'PATCH') {
    requireRole('admin');
    $data      = json_decode(file_get_contents('php://input'), true);
    $device_id = intval($data['device_id'] ?? 0);
    $status    = $data['status'] ?? null;

    // Handle scheduled_off update (can be set, cleared, or left unchanged)
    $has_sched   = array_key_exists('scheduled_off', $data);
    $sched_off   = $has_sched ? ($data['scheduled_off'] ?: null) : false;

    if (!$device_id) {
        http_response_code(400);
        echo json_encode(['error' => 'device_id required']);
        exit;
    }

    // Build query dynamically
    $fields = [];
    $types  = '';
    $vals   = [];

    if ($status !== null && in_array($status, ['ON','OFF'])) {
        $fields[] = 'status=?';
        $types   .= 's';
        $vals[]   = $status;
    }

    if ($sched_off !== false) { // explicitly provided (even if null = clear)
        $fields[] = 'scheduled_off=?';
        $types   .= 's';
        $vals[]   = $sched_off;
    }

    if (empty($fields)) {
        http_response_code(400);
        echo json_encode(['error' => 'Nothing to update']);
        exit;
    }

    $types .= 'i';
    $vals[] = $device_id;

    $stmt = $db->prepare('UPDATE devices SET ' . implode(',', $fields) . ' WHERE id=?');
    $stmt->bind_param($types, ...$vals);
    $stmt->execute();

    // Get room_id for health re-evaluation
    $r = $db->prepare('SELECT room_id, scheduled_off FROM devices WHERE id=?');
    $r->bind_param('i', $device_id);
    $r->execute();
    $devRow = $r->get_result()->fetch_assoc();
    $rid    = $devRow['room_id'];

    // Re-evaluate room health
    $occStmt = $db->prepare('SELECT occupancy FROM rooms WHERE id=?');
    $occStmt->bind_param('i', $rid);
    $occStmt->execute();
    $roomData = $occStmt->get_result()->fetch_assoc();

    $onStmt = $db->prepare("SELECT COUNT(*) as cnt FROM devices WHERE room_id=? AND status='ON'");
    $onStmt->bind_param('i', $rid);
    $onStmt->execute();
    $onCount = $onStmt->get_result()->fetch_assoc();

    $health = ($roomData['occupancy'] == 0 && $onCount['cnt'] > 0) ? 'Wastage' : 'Normal';
    $upd    = $db->prepare('UPDATE rooms SET health_status=? WHERE id=?');
    $upd->bind_param('si', $health, $rid);
    $upd->execute();

    // Log toggle if status changed
    if ($status !== null) {
        $log = $db->prepare('INSERT INTO usage_logs (room_id, device_id, energy_kwh) VALUES (?,?,0)');
        $log->bind_param('ii', $rid, $device_id);
        $log->execute();
    }

    echo json_encode([
        'success'      => true,
        'new_status'   => $status,
        'room_health'  => $health,
        'scheduled_off'=> $devRow['scheduled_off'],
    ]);

} elseif ($method === 'POST' && ($_GET['action'] ?? '') === 'check_schedules') {
    // ── Scheduler checker: fires auto-OFF for devices whose time has passed ──
    requireRole('admin');

    $stmt = $db->prepare("SELECT id, room_id FROM devices WHERE status='ON' AND scheduled_off IS NOT NULL AND scheduled_off <= NOW()");
    $stmt->execute();
    $due  = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

    $fired = [];
    foreach ($due as $dev) {
        // Turn OFF + clear schedule
        $upd = $db->prepare("UPDATE devices SET status='OFF', scheduled_off=NULL WHERE id=?");
        $upd->bind_param('i', $dev['id']);
        $upd->execute();

        // Re-evaluate room health
        $rid     = $dev['room_id'];
        $occStmt = $db->prepare('SELECT occupancy FROM rooms WHERE id=?');
        $occStmt->bind_param('i', $rid);
        $occStmt->execute();
        $occ = $occStmt->get_result()->fetch_assoc()['occupancy'] ?? 0;

        $onStmt = $db->prepare("SELECT COUNT(*) as cnt FROM devices WHERE room_id=? AND status='ON'");
        $onStmt->bind_param('i', $rid);
        $onStmt->execute();
        $onCnt = $onStmt->get_result()->fetch_assoc()['cnt'];

        $health  = ($occ == 0 && $onCnt > 0) ? 'Wastage' : 'Normal';
        $hStmt   = $db->prepare('UPDATE rooms SET health_status=? WHERE id=?');
        $hStmt->bind_param('si', $health, $rid);
        $hStmt->execute();

        // Auto-create alert
        $msg  = "Scheduled auto-OFF executed for device #" . $dev['id'] . " in room #$rid.";
        $ins  = $db->prepare("INSERT INTO alerts (room_id, message, severity, type) VALUES (?, ?, 'low', 'scheduled_off')");
        $ins->bind_param('is', $rid, $msg);
        $ins->execute();

        // Log it
        $log = $db->prepare('INSERT INTO usage_logs (room_id, device_id, energy_kwh) VALUES (?,?,0)');
        $log->bind_param('ii', $rid, $dev['id']);
        $log->execute();

        $fired[] = $dev['id'];
    }

    echo json_encode(['success' => true, 'fired' => $fired, 'count' => count($fired)]);
}