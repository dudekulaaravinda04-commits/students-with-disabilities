<?php
require_once 'db.php';

if (!isset($_SESSION['user_id'])) {
    header('Location: login.php');
    exit();
}

$user_id = $_SESSION['user_id'];

// Get user data
$stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
$stmt->execute([$user_id]);
$user = $stmt->fetch();

// Get user preferences
$stmt = $pdo->prepare("SELECT * FROM user_preferences WHERE user_id = ?");
$stmt->execute([$user_id]);
$preferences = $stmt->fetch();

if (!$preferences) {
    // Create default preferences
    $stmt = $pdo->prepare("INSERT INTO user_preferences (user_id) VALUES (?)");
    $stmt->execute([$user_id]);
    $preferences = ['font_size' => 'medium', 'high_contrast' => 0, 'dyslexic_font' => 0, 'auto_captions' => 1];
}

// Get learning statistics
$stmt = $pdo->prepare("
    SELECT 
        COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed,
        COUNT(CASE WHEN status = 'in_progress' THEN 1 END) as in_progress,
        SUM(time_spent) as total_time
    FROM user_progress 
    WHERE user_id = ?
");
$stmt->execute([$user_id]);
$stats = $stmt->fetch();

// Get recent activity
$stmt = $pdo->prepare("
    SELECT * FROM activity_logs 
    WHERE user_id = ? 
    ORDER BY created_at DESC 
    LIMIT 5
");
$stmt->execute([$user_id]);
$activities = $stmt->fetchAll();

// Get recommended resources
$stmt = $pdo->prepare("CALL GetUserRecommendations(?)");
$stmt->execute([$user_id]);
$recommendations = $stmt->fetchAll();

include 'navbar.php';
?>

<div class="dashboard-container">
    <div class="dashboard-header">
        <div class="container">
            <h1><i class="fas fa-tachometer-alt"></i> Welcome back, <?php echo htmlspecialchars($user['fullname']); ?>!</h1>
            <p>Your personalized inclusive learning dashboard</p>
        </div>
    </div>

    <div class="container">
        <!-- Quick Stats -->
        <div class="stats-grid-dashboard">
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-book-open"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['completed'] ?? 0; ?></h3>
                    <p>Courses Completed</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-spinner"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo $stats['in_progress'] ?? 0; ?></h3>
                    <p>In Progress</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-info">
                    <h3><?php echo floor(($stats['total_time'] ?? 0) / 60); ?></h3>
                    <p>Learning Hours</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-trophy"></i>
                </div>
                <div class="stat-info">
                    <h3><?php 
                        $stmt = $pdo->prepare("SELECT COUNT(*) as count FROM user_achievements WHERE user_id = ?");
                        $stmt->execute([$user_id]);
                        $achievements = $stmt->fetch();
                        echo $achievements['count'] ?? 0;
                    ?></h3>
                    <p>Achievements</p>
                </div>
            </div>
        </div>

        <!-- Recommended Resources -->
        <div class="resources-section">
            <div class="section-header">
                <h2><i class="fas fa-star"></i> Recommended for You</h2>
                <a href="resources.php" class="view-all">View All Resources →</a>
            </div>
            
            <div class="resources-grid">
                <?php if (!empty($recommendations)): ?>
                    <?php foreach ($recommendations as $resource): ?>
                        <div class="resource-card">
                            <div class="resource-icon">
                                <i class="fas <?php 
                                    echo $resource['resource_type'] == 'video' ? 'fa-video' : 
                                        ($resource['resource_type'] == 'audio' ? 'fa-headphones' : 
                                        ($resource['resource_type'] == 'document' ? 'fa-file-alt' : 'fa-gamepad')); 
                                ?>"></i>
                            </div>
                            <div class="resource-content">
                                <h3><?php echo htmlspecialchars($resource['title']); ?></h3>
                                <p><?php echo htmlspecialchars(substr($resource['description'], 0, 100)); ?>...</p>
                                <button onclick="location.href='view_resource.php?id=<?php echo $resource['id']; ?>'" class="btn-resource">
                                    Start Learning →
                                </button>
                            </div>
                        </div>
                    <?php endforeach; ?>
                <?php else: ?>
                    <div class="no-resources">
                        <p>No recommendations yet. Explore our <a href="resources.php">resources page</a>!</p>
                    </div>
                <?php endif; ?>
            </div>
        </div>

        <!-- Recent Activity -->
        <div class="recent-activity">
            <div class="section-header">
                <h2><i class="fas fa-history"></i> Recent Activity</h2>
            </div>
            <div class="activity-list">
                <?php if (!empty($activities)): ?>
                    <?php foreach ($activities as $activity): ?>
                        <div class="activity-item">
                            <div class="activity-icon">
                                <i class="fas fa-<?php echo $activity['action'] == 'login' ? 'sign-in-alt' : 'play-circle'; ?>"></i>
                            </div>
                            <div class="activity-details">
                                <h4><?php echo ucfirst($activity['action']); ?></h4>
                                <p><?php echo htmlspecialchars($activity['details']); ?></p>
                                <small><?php echo date('M j, Y g:i A', strtotime($activity['created_at'])); ?></small>
                            </div>
                        </div>
                    <?php endforeach; ?>
                <?php else: ?>
                    <div class="activity-item">
                        <p>No recent activity</p>
                    </div>
                <?php endif; ?>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="quick-actions">
            <div class="section-header">
                <h2><i class="fas fa-bolt"></i> Quick Actions</h2>
            </div>
            <div class="actions-grid">
                <div class="action-card" onclick="location.href='resources.php'">
                    <i class="fas fa-search"></i>
                    <h3>Browse Resources</h3>
                    <p>Find learning materials</p>
                </div>
                <div class="action-card" onclick="openAccessibilityMenu()">
                    <i class="fas fa-universal-access"></i>
                    <h3>Accessibility</h3>
                    <p>Customize your experience</p>
                </div>
                <div class="action-card" onclick="location.href='community.php'">
                    <i class="fas fa-users"></i>
                    <h3>Community</h3>
                    <p>Connect with others</p>
                </div>
                <div class="action-card" onclick="location.href='contact.php'">
                    <i class="fas fa-headset"></i>
                    <h3>Get Support</h3>
                    <p>24/7 assistance</p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Accessibility Menu Modal -->
<div id="accessibilityModal" class="modal" style="display: none;">
    <div class="modal-content">
        <div class="modal-header">
            <h2>Accessibility Settings</h2>
            <span class="close" onclick="closeAccessibilityModal()">&times;</span>
        </div>
        <div class="modal-body">
            <form id="accessibilityForm">
                <div class="form-group">
                    <label>Font Size</label>
                    <select name="font_size" id="font_size">
                        <option value="small" <?php echo $preferences['font_size'] == 'small' ? 'selected' : ''; ?>>Small</option>
                        <option value="medium" <?php echo $preferences['font_size'] == 'medium' ? 'selected' : ''; ?>>Medium</option>
                        <option value="large" <?php echo $preferences['font_size'] == 'large' ? 'selected' : ''; ?>>Large</option>
                        <option value="x-large" <?php echo $preferences['font_size'] == 'x-large' ? 'selected' : ''; ?>>Extra Large</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="checkbox-label">
                        <input type="checkbox" name="high_contrast" id="high_contrast" <?php echo $preferences['high_contrast'] ? 'checked' : ''; ?>>
                        High Contrast Mode
                    </label>
                </div>
                <div class="form-group">
                    <label class="checkbox-label">
                        <input type="checkbox" name="dyslexic_font" id="dyslexic_font" <?php echo $preferences['dyslexic_font'] ? 'checked' : ''; ?>>
                        Dyslexic Friendly Font
                    </label>
                </div>
                <div class="form-group">
                    <label class="checkbox-label">
                        <input type="checkbox" name="auto_captions" id="auto_captions" <?php echo $preferences['auto_captions'] ? 'checked' : ''; ?>>
                        Auto-Captions for Videos
                    </label>
                </div>
                <button type="submit" class="btn btn-primary">Save Preferences</button>
            </form>
        </div>
    </div>
</div>

<script>
function openAccessibilityMenu() {
    document.getElementById('accessibilityModal').style.display = 'block';
}

function closeAccessibilityModal() {
    document.getElementById('accessibilityModal').style.display = 'none';
}

document.getElementById('accessibilityForm')?.addEventListener('submit', async function(e) {
    e.preventDefault();
    
    const formData = new FormData(this);
    const response = await fetch('update_preferences.php', {
        method: 'POST',
        body: formData
    });
    
    const result = await response.json();
    if (result.success) {
        location.reload();
    }
});
</script>

<?php include 'footer.php'; ?>