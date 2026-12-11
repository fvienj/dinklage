<?php
include __DIR__ . '/../booking_lib.php';

if (!isset($_SESSION['role']) || $_SESSION['role'] !== 'Admin') {
    header("Location: ../index.php");
    exit();
}

// Auto-detect Laragon MySQL bin folder
$bins = glob("C:\\laragon\\bin\\mysql\\mysql-*\\bin\\");
$mysqlBin = $bins ? end($bins) : "";
$backupDir = __DIR__ . DIRECTORY_SEPARATOR;
$flash = null;

// 1. CREATE BACKUP
if (isset($_POST['create_backup'])) {
    $filename = "dinklage_backup_" . date("Y-m-d_H-i-s") . ".sql";
    $filepath = $backupDir . $filename;
    $passArg  = $pass !== "" ? "-p" . escapeshellarg($pass) : "";

    $command = "\"{$mysqlBin}mysqldump.exe\" -h {$host} -u {$user} {$passArg} {$db} > " . escapeshellarg($filepath);
    system($command, $result);

    if ($result === 0 && file_exists($filepath) && filesize($filepath) > 0) {
        saveAuditLog($conn, $_SESSION['email'], "Created database backup: $filename", "Security", "SUCCESS");
        $flash = ['success', "Backup created successfully: $filename"];
    } else {
        @unlink($filepath);
        saveAuditLog($conn, $_SESSION['email'], "Failed database backup", "Security", "FAILED");
        $flash = ['error', "Backup failed. Verify Laragon MySQL bin path."];
    }
}

// 2. RESTORE BACKUP
if (isset($_POST['restore_backup']) && !empty($_POST['backup_file'])) {
    $filename = basename($_POST['backup_file']);
    $filepath = $backupDir . $filename;
    $passArg  = $pass !== "" ? "-p" . escapeshellarg($pass) : "";

    if (pathinfo($filename, PATHINFO_EXTENSION) === 'sql' && file_exists($filepath)) {
        $command = "\"{$mysqlBin}mysql.exe\" -h {$host} -u {$user} {$passArg} {$db} < " . escapeshellarg($filepath);
        system($command, $result);

        if ($result === 0) {
            saveAuditLog($conn, $_SESSION['email'], "Restored database from: $filename", "Security", "SUCCESS");
            $flash = ['success', "Database successfully restored from: $filename"];
        } else {
            saveAuditLog($conn, $_SESSION['email'], "Failed database restore from: $filename", "Security", "FAILED");
            $flash = ['error', "Restore failed."];
        }
    } else {
        $flash = ['error', "Invalid .sql backup file selected."];
    }
}

// List only .sql files, newest first
$sqlPaths = glob($backupDir . "*.sql") ?: [];
usort($sqlPaths, fn($a, $b) => filemtime($b) - filemtime($a));
$files = array_map('basename', $sqlPaths);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Dinklage - Backup & Restore</title>
    <link rel="stylesheet" href="../<?= css() ?>">
</head>
<body>
    <?php navbar('backups', '../'); ?>

    <div class="container">
        <h1 class="page-title">Database Backup &amp; Recovery</h1>

        <?php if ($flash): ?>
            <div class="alert-<?= $flash[0] === 'success' ? 'success' : 'error' ?>"><?= e($flash[1]) ?></div>
        <?php endif; ?>

        <div class="card" style="margin-bottom: 24px;">
            <h2 style="margin-bottom: 10px;">Create Snapshot</h2>
            <p style="font-size: 14px; color: #4b5563; margin-bottom: 16px;">
                Exports a full <code>.sql</code> dump of <code>dinklage_db</code> (users, courts, encrypted reservations, and audit logs).
            </p>
            <form method="POST">
                <button class="btn-dark" style="max-width: 320px;" type="submit" name="create_backup">Create New Database Backup (.sql)</button>
            </form>
        </div>

        <div class="card">
            <h2 style="margin-bottom: 14px;">Restore from Backup</h2>
            <?php if (!$files): ?>
                <p style="color: #6b7280; font-size: 14px;">No <code>.sql</code> backups found yet.</p>
            <?php else: ?>
                <form method="POST" style="display: flex; gap: 12px; flex-wrap: wrap;">
                    <select name="backup_file" required style="flex: 1; min-width: 260px; padding: 11px 14px; border: 1px solid #9ca3af; border-radius: 8px; font-size: 14px;">
                        <?php foreach ($files as $file): ?>
                            <option value="<?= e($file) ?>"><?= e($file) ?></option>
                        <?php endforeach; ?>
                    </select>
                    <button type="submit" name="restore_backup" class="btn-danger" onclick="return confirm('Restore database to this backup? Current changes since this snapshot will be overwritten.');">
                        Restore Selected Backup
                    </button>
                </form>
            <?php endif; ?>
        </div>
    </div>
</body>
</html>