<?php
require_once 'config/config.php';
require_once 'classes/RealEstateDatabase.php';

$db = new RealEstateDatabase();
$propertyId = isset($_GET['id']) ? (int)$_GET['id'] : 0;
$property = $db->getPropertyById($propertyId);
$message = '';
$favoriteMessage = '';

// Handle Add to Favorites
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_favorite'])) {
    if (isset($_SESSION['user'])) {
        $userId = (int)$_SESSION['user']['userId'];
        $result = $db->addFavorite($userId, $propertyId);
        if ($result) {
            $favoriteMessage = 'success';
        } else {
            $favoriteMessage = 'already';
        }
    }
}
?>
<?php include 'includes/header.php'; ?>

<h2>Property Details</h2>

<?php if (!$property): ?>
    <p class="error">Property not found.</p>
<?php else: ?>

<?php
$type = strtolower($property['propertyType']);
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

<div class="card">
    <img src="<?= $img ?>" 
         alt="<?= htmlspecialchars($property['title']) ?>"
         style="width:100%; height:400px; object-fit:cover; border-radius:8px; margin-bottom:10px;">
    <h3><?= htmlspecialchars($property['title']) ?></h3>
    <p><strong>Type:</strong> <?= htmlspecialchars($property['propertyType']) ?></p>
    <p><strong>Address:</strong> <?= htmlspecialchars($property['address']) ?></p>
    <p><strong>City:</strong> <?= htmlspecialchars($property['city']) ?></p>
    <p><strong>Price:</strong> $<?= number_format($property['price'], 2) ?></p>
    <p><strong>Status:</strong> <?= htmlspecialchars($property['status']) ?></p>
    <p><strong>Agent:</strong> <?= htmlspecialchars($property['agentName']) ?></p>
</div>

<?php if (isset($_SESSION['user']) && in_array($_SESSION['user']['userType'], ['buyer', 'renter'], true)): ?>

    <?php if ($favoriteMessage === 'success'): ?>
        <p class="success"> Added to favorites successfully!</p>
    <?php elseif ($favoriteMessage === 'already'): ?>
        <p class="error"> Already in your favorites!</p>
    <?php endif; ?>

    <div class="card">
        <h3>Actions</h3>
        
        <!-- Add to Favorites -->
        <form method="POST">
            <input type="hidden" name="add_favorite" value="1">
            <button type="submit"> Add to Favorites</button>
        </form>
        
        <br>
        
        <!-- Submit Inquiry -->
        <a href="submit_inquiry.php?propertyId=<?= (int)$property['propertyId'] ?>">
             Submit Inquiry
        </a>
    </div>

<?php endif; ?>
<?php endif; ?>

<?php include 'includes/footer.php'; ?>

