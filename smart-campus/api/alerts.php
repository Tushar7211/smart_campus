<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireAuth();

$db     = getDB();
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $resolved = intval($_GET['resolved'] ?? 0);
    $stmt = $db->prepare('SELECT a.*, r.name as room_name FROM alerts a LEFT JOIN rooms r ON a.room_id=r.id WHERE a.is_resolved=? ORDER BY a.created_at DESC');
    $stmt->bind_param('i', $resolved);
    $stmt->execute();
    echo json_encode(['success' => true, 'alerts' => $stmt->get_result()->fetch_all(MYSQLI_ASSOC)]);

} elseif ($method === 'POST') {
    requireRole('admin');
    $data = json_decode(file_get_contents('php://input'), true);
    $room_id  = intval($data['room_id']  ?? 0) ?: null;
    $message  = trim($data['message']   ?? '');
    $severity = $data['severity']        ?? 'medium';
    $type     = $data['type']            ?? 'general';
    if (!$message) { http_response_code(400); echo json_encode(['error'=>'Message required']); exit; }
    $stmt = $db->prepare('INSERT INTO alerts (room_id, message, severity, type) VALUES (?,?,?,?)');
    $stmt->bind_param('isss', $room_id, $message, $severity, $type);
    $stmt->execute();
    $alert_id = $db->insert_id;
    echo json_encode(['success' => true, 'alert_id' => $alert_id]);

} elseif ($method === 'PATCH') {
    requireRole('admin');
    $data = json_decode(file_get_contents('php://input'), true);
    $id   = intval($data['id'] ?? 0);
    if (!$id) { http_response_code(400); echo json_encode(['error'=>'Alert ID required']); exit; }
    $stmt = $db->prepare('UPDATE alerts SET is_resolved=1 WHERE id=?');
    $stmt->bind_param('i', $id);
    $stmt->execute();
    echo json_encode(['success' => true]);
}
