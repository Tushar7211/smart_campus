<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireAuth();

$db     = getDB();
$method = $_SERVER['REQUEST_METHOD'];
$role   = $_SESSION['role'];

if ($method === 'GET') {
    // Faculty sees only their assigned rooms
    if ($role === 'faculty') {
        $uid  = $_SESSION['user_id'];
        $sql  = 'SELECT r.*, u.name AS faculty_name FROM rooms r LEFT JOIN users u ON r.assigned_faculty_id = u.id WHERE r.assigned_faculty_id = ?';
        $stmt = $db->prepare($sql);
        $stmt->bind_param('i', $uid);
    } else {
        $sql  = 'SELECT r.*, u.name AS faculty_name FROM rooms r LEFT JOIN users u ON r.assigned_faculty_id = u.id ORDER BY r.id';
        $stmt = $db->prepare($sql);
    }
    $stmt->execute();
    $rooms = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

    // Attach devices to each room
    foreach ($rooms as &$room) {
        $rid   = $room['id'];
        $dstmt = $db->prepare('SELECT id, type, status, power_watts FROM devices WHERE room_id = ?');
        $dstmt->bind_param('i', $rid);
        $dstmt->execute();
        $room['devices'] = $dstmt->get_result()->fetch_all(MYSQLI_ASSOC);

        // Compute live health
        $idle    = ($room['occupancy'] == 0);
        $anyOn   = false;
        foreach ($room['devices'] as $d) { if ($d['status'] === 'ON') { $anyOn = true; break; } }
        if ($idle && $anyOn) $room['health_status'] = 'Wastage';
    }

    echo json_encode(['success' => true, 'rooms' => $rooms]);
} elseif ($method === 'PATCH') {
    requireRole('admin');
    $data = json_decode(file_get_contents('php://input'), true);
    $id   = intval($data['id'] ?? 0);
    $occ  = intval($data['occupancy'] ?? 0);
    if (!$id) { http_response_code(400); echo json_encode(['error'=>'Room ID required']); exit; }
    $stmt = $db->prepare('UPDATE rooms SET occupancy=? WHERE id=?');
    $stmt->bind_param('ii', $occ, $id);
    $stmt->execute();
    // Re-evaluate health
    $stmt2 = $db->prepare("SELECT COUNT(*) as cnt FROM devices WHERE room_id=? AND status='ON'");
    $stmt2->bind_param('i', $id);
    $stmt2->execute();
    $row    = $stmt2->get_result()->fetch_assoc();
    $health = ($occ == 0 && $row['cnt'] > 0) ? 'Wastage' : 'Normal';
    $stmt3  = $db->prepare('UPDATE rooms SET health_status=? WHERE id=?');
    $stmt3->bind_param('si', $health, $id);
    $stmt3->execute();
    echo json_encode(['success' => true, 'health_status' => $health]);
}
