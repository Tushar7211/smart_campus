<?php
header('Content-Type: application/json');
require_once '../config/db.php';
require_once '../config/session.php';
requireAuth();

$db     = getDB();
$role   = strtolower($_SESSION['role']); 
$uid    = $_SESSION['user_id'];
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {

    if (isset($_GET['notif_count'])) {
        $s = $db->prepare("SELECT COUNT(*) as cnt FROM notifications WHERE user_id=? AND is_read=0");
        $s->bind_param('i', $uid); $s->execute();
        echo json_encode(['success'=>true, 'count'=>$s->get_result()->fetch_assoc()['cnt']]);
        exit;
    }

    if (isset($_GET['notifications'])) {
        $s = $db->prepare("SELECT n.*, c.description as complaint_desc FROM notifications n LEFT JOIN complaints c ON n.complaint_id=c.id WHERE n.user_id=? ORDER BY n.created_at DESC LIMIT 40");
        $s->bind_param('i', $uid); $s->execute();
        echo json_encode(['success'=>true, 'notifications'=>$s->get_result()->fetch_all(MYSQLI_ASSOC)]);
        exit;
    }

    if (isset($_GET['mark_read'])) {
        $s = $db->prepare("UPDATE notifications SET is_read=1 WHERE user_id=?");
        $s->bind_param('i', $uid); $s->execute();
        echo json_encode(['success'=>true]);
        exit;
    }

    // 
    if ($role === 'admin' || $role === 'faculty') {
        $stmt = $db->prepare('SELECT c.*, r.name as room_name, u.name as reporter_name, u.id as reported_by FROM complaints c LEFT JOIN rooms r ON c.room_id=r.id JOIN users u ON c.reported_by=u.id ORDER BY c.created_at DESC');
    } else {
        // student — filter by their own user_id
        $stmt = $db->prepare('SELECT c.*, r.name as room_name FROM complaints c LEFT JOIN rooms r ON c.room_id=r.id WHERE c.reported_by=? ORDER BY c.created_at DESC');
        $stmt->bind_param('i', $uid);
    }
    $stmt->execute();
    echo json_encode(['success'=>true, 'complaints'=>$stmt->get_result()->fetch_all(MYSQLI_ASSOC)]);

} elseif ($method === 'POST') {

    if (isset($_GET['action']) && $_GET['action'] === 'remind') {
        $cid = intval($_POST['complaint_id'] ?? 0);
        if (!$cid) { http_response_code(400); echo json_encode(['error'=>'complaint_id required']); exit; }
        $chk = $db->prepare("SELECT reported_by, description, status, reminder_sent_at FROM complaints WHERE id=?");
        $chk->bind_param('i', $cid); $chk->execute();
        $comp = $chk->get_result()->fetch_assoc();
        if (!$comp) { http_response_code(404); echo json_encode(['error'=>'Not found']); exit; }
        if ($comp['reported_by'] != $uid) { http_response_code(403); echo json_encode(['error'=>'Not your complaint']); exit; }
        if ($comp['status'] === 'Resolved') { echo json_encode(['error'=>'Already resolved']); exit; }
        if ($comp['reminder_sent_at'] && (time() - strtotime($comp['reminder_sent_at'])) < 3600) {
            echo json_encode(['error'=>'Please wait at least 1 hour before sending another reminder.']); exit;
        }
        $upd = $db->prepare("UPDATE complaints SET reminder_count=reminder_count+1, reminder_sent_at=NOW() WHERE id=?");
        $upd->bind_param('i', $cid); $upd->execute();
        $admins = $db->query("SELECT id FROM users WHERE role='admin'")->fetch_all(MYSQLI_ASSOC);
        $short  = mb_substr($comp['description'], 0, 60) . (mb_strlen($comp['description'])>60 ? '...' : '');
        $msg    = "Reminder: Complaint #$cid is still unresolved - \"$short\"";
        foreach ($admins as $a) {
            $ins = $db->prepare("INSERT INTO notifications (user_id, complaint_id, message, type) VALUES (?,?,?,'reminder')");
            $ins->bind_param('iis', $a['id'], $cid, $msg); $ins->execute();
        }
        echo json_encode(['success'=>true, 'message'=>'Reminder sent to admin.']);
        exit;
    }

    $rid  = intval($_POST['room_id'] ?? 0) ?: null;
    $desc = trim($_POST['description'] ?? '');
    if (!$desc) { http_response_code(400); echo json_encode(['error'=>'Description required']); exit; }

    $media_path = null;
    $doc_path   = null;
    $uploadDir  = __DIR__ . '/uploads/';

    
    if (!is_dir($uploadDir)) {
        mkdir($uploadDir, 0755, true);
    }

    if (!empty($_FILES['media']['name'])) {
        $f = $_FILES['media'];
        $allowed = ['image/jpeg','image/png','image/gif','image/webp','video/mp4','video/webm','video/quicktime'];
        if (!in_array($f['type'], $allowed)) { echo json_encode(['error'=>'Media must be JPG/PNG/GIF/WebP or MP4/WebM/MOV']); exit; }
        if ($f['size'] > 10*1024*1024)       { echo json_encode(['error'=>'Media must be under 10MB']); exit; }
        $ext   = strtolower(pathinfo($f['name'], PATHINFO_EXTENSION));
        $fname = 'media_'.$uid.'_'.time().'.'.$ext;
        if (!move_uploaded_file($f['tmp_name'], $uploadDir.$fname)) {
            echo json_encode(['error'=>'Failed to save media file. Check server permissions.']); exit;
        }
        $media_path = 'uploads/'.$fname;
    }

    if (!empty($_FILES['document']['name'])) {
        $f = $_FILES['document'];
        $allowed = ['application/pdf','application/vnd.ms-excel','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'];
        if (!in_array($f['type'], $allowed)) { echo json_encode(['error'=>'Document must be PDF or Excel']); exit; }
        if ($f['size'] > 5*1024*1024)        { echo json_encode(['error'=>'Document must be under 5MB']); exit; }
        $ext   = strtolower(pathinfo($f['name'], PATHINFO_EXTENSION));
        $fname = 'doc_'.$uid.'_'.time().'.'.$ext;
        if (!move_uploaded_file($f['tmp_name'], $uploadDir.$fname)) {
            echo json_encode(['error'=>'Failed to save document file. Check server permissions.']); exit;
        }
        $doc_path = 'uploads/'.$fname;
    }

    $stmt = $db->prepare('INSERT INTO complaints (room_id, reported_by, description, media_path, document_path) VALUES (?,?,?,?,?)');
    $stmt->bind_param('iisss', $rid, $uid, $desc, $media_path, $doc_path);
    $stmt->execute();
    echo json_encode(['success'=>true, 'complaint_id'=>$db->insert_id]);

} elseif ($method === 'PATCH') {
    requireRole('admin', 'faculty');
    $data   = json_decode(file_get_contents('php://input'), true);
    $id     = intval($data['id']     ?? 0);
    $status = $data['status']        ?? '';
    if (!$id || !in_array($status, ['Pending','Acknowledged','Resolved'])) {
        http_response_code(400); echo json_encode(['error'=>'Valid id and status required']); exit;
    }
    $stmt = $db->prepare('UPDATE complaints SET status=? WHERE id=?');
    $stmt->bind_param('si', $status, $id); $stmt->execute();

    if ($status === 'Resolved') {
        $q = $db->prepare("SELECT reported_by, description FROM complaints WHERE id=?");
        $q->bind_param('i', $id); $q->execute();
        $row   = $q->get_result()->fetch_assoc();
        $short = mb_substr($row['description'], 0, 60) . (mb_strlen($row['description'])>60 ? '...' : '');
        $msg   = "Your complaint #$id has been resolved: \"$short\"";
        $ins   = $db->prepare("INSERT INTO notifications (user_id, complaint_id, message, type) VALUES (?,?,?,'resolved')");
        $ins->bind_param('iis', $row['reported_by'], $id, $msg); $ins->execute();
    }
    echo json_encode(['success'=>true]);
}