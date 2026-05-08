<?php
require_once 'config/config.php';
require_once 'includes/auth.php';
require_once 'classes/RealEstateDatabase.php';
requireRole(['buyer', 'renter']);

$db = new RealEstateDatabase();
$userId = (int)$_SESSION['user']['userId'];
$userDetails = $db->getUserDetails($userId);
$favorites = $userDetails['favorites'] ?? [];
?>
<?php include 'includes/header.php'; ?>

<h2>My Saved Properties</h2>

<?php if (empty($favorites)): ?>
    <div class="card">
        <p>You have not saved any properties yet.</p>
        <a href="properties.php">Browse Properties</a>
    </div>
<?php else: ?>
    <?php foreach ($favorites as $fav): ?>
    <div class="card">
        <?php
        $sql = "SELECT propertyType FROM Properties WHERE propertyId = :propertyId";
        $type = strtolower($fav['propertyType'] ?? '');
        if ($type === 'house') {
            $img = "image/mansion.png";
        } elseif ($type === 'apartment') {
            $img = "image/Apartment.png";
        } elseif ($type === 'studio') {
            $img = "image/studio.png";
        } elseif ($type === 'condo') {
            $img = "image/condo.png";
        } else {
            $img = "image/mansion.png";
        }
        ?>
        <img src="<?= $img ?>"
             alt="<?= htmlspecialchars($fav['title']) ?>"
             style="width:100%; height:400px; object-fit:cover; border-radius:8px; margin-bottom:10px;">
        <h3><?= htmlspecialchars($fav['title']) ?></h3>
        <p><strong>Saved on:</strong> <?= htmlspecialchars($fav['savedDate']) ?></p>
        <a href="property_details.php?id=<?= (int)$fav['propertyId'] ?>">View Details</a>
    </div>
    <?php endforeach; ?>
<?php endif; ?>

<?php include 'includes/footer.php'; ?>