// lib/constants/app_constants.dart

import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFFEB3022);
  static const Color black = Colors.black;
  static const Color white = Colors.white;
  
  // Text Colors
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color textLight = Colors.black26;
  
  // Background
  static const Color background = Colors.white;
}

class AppSizes {
  // Icon Sizes
  static const double iconLarge = 100.0;
  static const double iconMedium = 24.0;
  static const double iconSmall = 16.0;
  
  // Font Sizes
  static const double fontXLarge = 40.0;
  static const double fontLarge = 28.0;
  static const double fontMedium = 18.0;
  
  // Spacing
  static const double spacing4 = 4.0;
  static const double spacing5 = 5.0;
  static const double spacing6 = 6.0;
  static const double spacing7 = 7.0;
  static const double spacing8 = 8.0;
  static const double spacing10 = 10.0;
  static const double spacing12 = 12.0;
  static const double spacing14 = 14.0;
  static const double spacing15 = 15.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing25 = 25.0;
  static const double spacing28 = 28.0;
  static const double spacing30 = 30.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing50 = 50.0;
  static const double spacing60 = 60.0;
  
  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 25.0;
  static const double radius10 = 10.0;
  static const double radius20 = 20.0;
  
  // Button Height
  static const double buttonHeight = 55.0;
  static const double buttonHeightSmall = 50.0;
  
  // Container Sizes
  static const double iconContainerSize = 50.0;
  static const double searchBoxHeight = 60.0;
  static const double carouselHeight = 200.0;
  static const double horizontalProductHeight = 200.0;
  static const double productCardWidth = 320.0;
  static const double productImageWidth = 180.0;
  static const double productImageHeight = 220.0;
  
  // Image Width
  static const double googleIconWidth = 50.0;
  
  // Animation Duration
  static const int animationDuration = 800;
}

class AppImages {
  static const String splashBackground = "images/sy.jpeg";
  static const String onboarding1 = "images/splash1.png";
  static const String onboarding2 = "images/splash2.png";
  static const String onboarding3 = "images/splash3.png";
  static const String loginLogo = "images/freed.png";
  static const String googleIcon = "images/google.png";
}

class AppStrings {
  // App Name
  static const String appName = "MA SHOP";
  
  // Onboarding
  static const String onboarding1Title = "En Yeni Moda Koleksiyonlarını Keşfedin";
  static const String onboarding1Body = "Şimdi en yeni giyim ve moda koleksiyonlarını keşfedin.";
  
  static const String onboarding2Title = "Her Duruma Uygun Moda";
  static const String onboarding2Body = "Günlük ve resmi kıyafetlerden şıklığınızı tamamlayacak her şey.";
  
  static const String onboarding3Title = "Şimdi Alışverişe Başlayın!";
  static const String onboarding3Body = "Şimdi alışverişe başlayın ve rahat ve güvenli bir alışveriş deneyimi yaşayın.";
  
  static const String startShopping = "Alışverişe Başla";
  
  // Login Screen
  static const String enterEmail = "Enter Email";
  static const String enterPassword = "Enter Password";
  static const String forgotPassword = "Forgot your password?";
  static const String login = "Log In";
  static const String connectWithGoogle = "Connect with Google";
  static const String dontHaveAccount = "Don't have an account? ";
  static const String signUp = "Sign Up";
  
  // Signup Screen
  static const String enterName = "Enter Name";
  static const String enterPhone = "Enter Phone Number";
  static const String confirmPassword = "Confirm Password";
  static const String alreadyHaveAccount = "Already have an account? ";
  static const String accountCreated = "Account Created";
  static const String accountCreatedMessage = "Your account has been created successfully. A verification email has been sent.";
  static const String ok = "OK";
  
  // Forgot Password Screen
  static const String forgotPasswordTitle = "Forgot Password";
  static const String forgotPasswordDesc = "Please enter your email address. You will receive a link to create or set a new password via email.";
  static const String emailAddress = "Email Address";
  static const String sendEmail = "Send Email";
  static const String missingEmail = "Missing Email";
  static const String missingEmailDesc = "Please enter an email address.";
  static const String invalidEmailTitle = "Invalid Email";
  static const String invalidEmailDesc = "Please enter a valid email address.";
  static const String success = "Success";
  static const String passwordResetSent = "Password reset email has been sent.";
  static const String userNotFoundTitle = "User Not Found";
  static const String userNotFoundDesc = "No user found for this email.";
  static const String error = "Error";
  static const String unexpectedErrorTitle = "Unexpected Error";
  static const String unexpectedErrorDesc = "An unexpected error occurred. Please try again.";
  
  // Home Screen
  static const String findYourProduct = "Find your product";
  static const String bestSeller = "Best Seller";
  static const String newestProducts = "Newest Products";
  static const String noProductsFound = "No products found";
  static const String filterByPrice = "Filter by Price";
  static const String filterByRating = "Filter by Rating";
  static const String addedToFavorites = "Product added to favorites!";
  static const String removedFromFavorites = "Product removed from favorites!";
  static const String failedToAdd = "Failed to add product to favorites.";
  static const String failedToRemove = "Failed to remove product from favorites.";
  
  // Cart Screen
  static const String cart = "Cart";
  static const String selectAll = "Select All";
  static const String yourCartIsEmpty = "Your cart is empty!";
  static const String startAddingItems = "Start adding items to your cart.";
  static const String totalPayment = "Total Payment";
  static const String checkout = "Checkout";
  static const String noSelection = "No Selection";
  static const String selectAtLeastOne = "Please select at least one product to proceed with checkout.";
  static const String selectProductsToDelete = "Please select products to delete.";
  static const String confirmDeletion = "Confirm Deletion";
  static const String confirmDeletionDesc = "Are you sure you want to delete selected items?";
  
  // Favorites Screen
  static const String favoriteProducts = "Favorite Products";
  static const String search = "Search...";
  static const String favoritesCount = "Favorites count: ";
  static const String selectAllText = "Select all";
  static const String emptyFavorites = "The favorites list is empty";
  static const String startAddingFavorites = "Start adding your favorite products now!";
  static const String confirmDeleteFavorites = "Are you sure you want to delete selected items from favorites?";
  static const String productAddedToCart = "Product added to cart.";
  static const String productRemovedFromFavorites = "Product removed from favorites.";
  static const String failedToAddToCart = "Failed to add product to cart.";
  static const String failedToRemoveFromFavorites = "Failed to remove product.";
  static const String pleaseLogin = "Please log in to see your favorites.";
  static const String noFavoritesFound = "No favorites found.";
  static const String cancel = "Cancel";
  static const String delete = "Delete";
  
  // Profile Screen
  static const String profile = "Profile";
  static const String accountVerified = "Account Verified";
  static const String accountNotVerified = "Account Not Verified";
  static const String verifyEmail = "Verify Email";
  static const String settings = "Settings";
  static const String personalInfo = "Personal Info";
  static const String myPurchases = "My purchases";
  static const String logOut = "Log Out";
  static const String confirmLogout = "Confirm Logout";
  static const String confirmLogoutDesc = "Are you sure you want to log out?";
  static const String errorLoadingData = "Error loading data";
  static const String userNotFound = "User not found";
  static const String emailSent = "Email Sent";
  static const String checkEmailVerification = "Please check your email for verification.";
  static const String failedToSendEmail = "Failed to send verification email.";
  static const String failedToLogout = "Failed to log out. Please try again.";
  static const String unknownUser = "Unknown";
  static const String noJobTitle = "No Job Title";
  
  // Confirmed Orders Screen
  static const String myOrders = "My Orders";
  static const String noConfirmedOrders = "No confirmed orders yet.";
  static const String price = "Price";
  static const String category = "Category";
  static const String confirmCancelOrder = "Confirm Deletion";
  static const String confirmCancelOrderDesc = "Are you sure you want to cancel this order?";
  static const String orderCancelled = "Order Cancelled";
  static const String orderCancelledDesc = "The order has been successfully cancelled.";
  static const String statusCancelled = "iptal edildi";
  static const String statusConfirmed = "confirmed";
  
  // Product Screen
  static const String productOverview = "Product Overview";
  static const String productNotFound = "Product not found";
  static const String productAddedToCart1 = "Ürün sepete eklendi";

    // Shipping Address Screen
  static const String shippingAddress = "Shipping Address";
  static const String noName = "No Name";
  static const String noPhone = "No Phone Number";
  static const String noAddress = "No Address";
  static const String changeAddress = "Change Address";
  static const String confirmOrder = "Confirm Order";
  static const String addAddress = "Add Address";
  static const String addOrUpdateAddress = "Add/Update Address";
  static const String fullName = "Full Name";
  static const String mobileNumber = "Mobile Number";
  static const String address = "Address";
  static const String saveAddress = "Save Address";
  static const String fullNameRequired = "Full Name is required.";
  static const String validPhoneRequired = "Valid Mobile Number is required.";
  static const String addressRequired = "Address is required.";
  static const String failedToSaveAddress = "Failed to save address. Please try again.";
  static const String addEmailMessage = "قم باضافة بريد الكتروني";


  // Payment Method Screen
static const String paymentMethod = "Payment Method";
static const String amazonPay = "Amazon Pay";
static const String creditCard = "Credit Card";
static const String paypal = "Paypal";
static const String edit = "Edit";
static const String noCardDataFound = "No card data found";
static const String subTotal = "Sub-Total";
static const String shippingFee = "Shipping Fee";
static const String confirmPayment = "Confirm Payment";
static const String optionInDevelopment = "Option in Development";
static const String optionInDevelopmentDesc = "This payment method is currently under development.";
static const String noUserSignedIn = "No user is signed in.";
static const String expiry = "Expiry";


// Order Success Screen
static const String orderWillBeDelivered = "Your order wil be delivered soon.";
static const String thankYou = "Thank You! For Choosing our app.";
static const String continueShopping = "Continue Shopping";
static const String goToConfirmedProducts = "Go To Confirmed Products";


// Order Confirm Screen
static const String shippingOrder = "Shipping order";
static const String deliveryMethod = "Delivery Method";
static const String change = "Change";
static const String total = "Total:";
static const String homeDelivery = "Home Delivery";
static const String twoDays = "2-3 days";
static const String loading = "Loading...";
static const String noAddressAvailable = "No address available";
static const String noNameAvailable = "No name available";
static const String failedToLoadAddress = "Failed to load address";
static const String failedToLoadName = "Failed to load name";
static const String failedToLoadCard = "Failed to load card number";


// Help and Support Screen
static const String helpAndSupport = "Help & Support";
static const String howToGetInTouch = "How would you like to get in touch with us?";
static const String emailSupport = "Email Support";
static const String callUs = "Call Us";
static const String visitSupportPage = "Visit Our Support Page";
static const String couldNotLaunchEmail = "Could not launch email app";
static const String couldNotLaunchPhone = "Could not launch phone app";
static const String couldNotLaunchWebsite = "Could not launch the support page";
static const String supportSubject = "Destek Talebi";
static const String supportBody = "Merhaba, destek almak istiyorum ...";


// Card Input Screen
static const String enterCardInfo = "Enter Card Information";
static const String cardHolder = "Card Holder";
static const String cardNumber = "Card Number";
static const String validThru = "Valid Thru";
static const String cvv = "CVV";
static const String saveCardInfo = "Save Card Info";
static const String cardNumberHint = "0000 0000 0000 0000";
static const String validThruHint = "MM/YY";
static const String cvvHint = "***";
static const String userNotLoggedIn = "Error: User not logged in!";
static const String eruserNotFound = "Error: User not found!";
static const String cardInfoUpdated = "Card information updated successfully!";
static const String errorUpdatingCard = "Error updating card info";
static const String dismiss = "Dismiss";
  
  
  // Tabs
  static const String tabAll = "All";
  static const String tabKids = "Kids";
  static const String tabWomens = "Women's";
  static const String tabShoes = "Shoes";
  static const String tabMan = "man";
  
  // Validation Messages
  static const String emailEmpty = "Email cannot be empty.";
  static const String emailInvalid = "Invalid email format.";
  static const String passwordEmpty = "Password cannot be empty.";
  static const String passwordShort = "Password must be at least 6 characters.";
  static const String nameEmpty = "Name cannot be empty.";
  static const String phoneEmpty = "Phone number cannot be empty.";
  static const String phoneInvalid = "Invalid phone number format.";
  static const String phoneExceed = "Phone number cannot exceed 10 digits.";
  static const String confirmPasswordEmpty = "Please confirm your password.";
  static const String passwordsNotMatch = "Passwords do not match.";
  
  // Error Messages
  static const String userNotFound1 = "No user found for that email.";
  static const String wrongPassword = "Incorrect password.";
  static const String unexpectedError = "An unexpected error occurred.";
  static const String googleSignInError = "Error signing in with Google";
  static const String emailInUse = "The email is already in use.";
  static const String weakPassword = "The password is too weak.";
}