<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireAuth();

$db     = getDB();
$method = $_SERVER['REQUEST_METHOD'];
$role   = $_SESSION['role'];

if ($method === 'GET') {
    $stmt = $db->prepare('
        SELECT m.*, r.name as room_name, u1.name as reporter_name, u2.name as assignee_name
        FROM maintenance m
        LEFT JOIN rooms r  ON m.room_id     = r.id
        LEFT JOIN users u1 ON m.reported_by = u1.id
        LEFT JOIN users u2 ON m.assigned_to = u2.id
        ORDER BY m.created_at DESC
    ');
    $stmt->execute();
    echo json_encode(['success' => true, 'tickets' => $stmt->get_result()->fetch_all(MYSQLI_ASSOC)]);

} elseif ($method === 'POST') {
    $data     = json_decode(file_get_contents('php://input'), true);
    $room_id  = intval($data['room_id']   ?? 0) ?: null;
    $issue    = trim($data['issue']       ?? '');
    $priority = $data['priority']         ?? 'Medium';
    $uid      = $_SESSION['user_id'];
    if (!$issue) { http_response_code(400); echo json_encode(['error'=>'Issue description required']); exit; }
    $stmt = $db->prepare('INSERT INTO maintenance (room_id, issue, reported_by, priority) VALUES (?,?,?,?)');
    $stmt->bind_param('isis', $room_id, $issue, $uid, $priority);
    $stmt->execute();
    echo json_encode(['success' => true, 'ticket_id' => $db->insert_id]);

} elseif ($method === 'PATCH') {
    requireRole('admin');
    $data   = json_decode(file_get_contents('php://input'), true);
    $id     = intval($data['id']     ?? 0);
    $status = $data['status']        ?? '';
    $assign = intval($data['assigned_to'] ?? 0) ?: null;
    if (!$id) { http_response_code(400); echo json_encode(['error'=>'Ticket ID required']); exit; }
    $stmt = $db->prepare('UPDATE maintenance SET status=?, assigned_to=? WHERE id=?');
    $stmt->bind_param('sii', $status, $assign, $id);
    $stmt->execute();
    echo json_encode(['success' => true]);
}
