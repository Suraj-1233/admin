// ✅ Use "compat" versions to work with importScripts (non-module SW)
importScripts("https://www.gstatic.com/firebasejs/11.0.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/11.0.1/firebase-messaging-compat.js");

// ✅ Your Firebase config
const firebaseConfig = {
  apiKey: "AIzaSyAHJzs3Ra6ZftpH5TlymL4zQzi-sUJfmhU",
  authDomain: "laundry-admin-752da.firebaseapp.com",
  projectId: "laundry-admin-752da",
  storageBucket: "laundry-admin-752da.firebasestorage.app",
  messagingSenderId: "737542831979",
  appId: "1:737542831979:web:5436d694fd4482c321962e",
  measurementId: "G-9PCQ3DVQ6X"
};

// ✅ Initialize Firebase
firebase.initializeApp(firebaseConfig);

// ✅ Get Firebase Messaging instance
const messaging = firebase.messaging();

// ✅ Handle background push notifications
messaging.onBackgroundMessage(function (payload) {
  console.log("📩 Received background message: ", payload);

  const notificationTitle = payload.notification?.title || "New Notification";
  const notificationOptions = {
    body: payload.notification?.body || "",
    icon: "/icons/Icon-192.png", // optional: path to your app icon
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
