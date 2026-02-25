<?php
header('Content-Type: application/json');
require_once '../config/session.php';
requireAuth();
echo json_encode(['success' => true, 'user' => currentUser()]);
