// Remote API URL
const String remoteBaseUrl = 'http://152.53.82.172:4000/api/v1/';


// Default to remote URL, change this during development as needed
const String baseUrl = remoteBaseUrl;

// API endpoints
const String logins = 'users/login';
const String currentOrders = 'delivery-riders/current-orders';
const String cancelledOrders = 'delivery-riders/cancelled-orders';
const String onHoldOrders = 'delivery-riders/on-hold-orders';
const String preEndPoints = 'delivery-riders';
const String startOrder = 'orders/'; // Add order ID after this

const String cancelOrder = 'delivery-riders/cancel-order/'; // Add order ID after this
const String completeOrder = 'delivery-riders/complete-order/'; // Add order ID after this
const String updateOrderStatus = 'orders/'; // Add order ID and /status after this