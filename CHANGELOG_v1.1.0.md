# WORLD LIFE 3D v1.1.0 — Graphics & Vehicle Upgrade

## এই সংস্করণে করা পরিবর্তন

- Player-এর Capsule-only visual বদলে primitive-mesh humanoid character করা হয়েছে।
- চলার সময় Player visual-এ হালকা body bob এবং sway animation যোগ করা হয়েছে।
- Touch drag দিয়ে third-person camera orbit এবং vertical angle control যোগ করা হয়েছে।
- On-foot CAM button দিয়ে camera direction ঘোরানো যায়।
- Island terrain-এ vertex-color ভিত্তিক grass, sand ও rocky-ground variation যোগ করা হয়েছে।
- Building facades-এ additional windows, roof rims এবং floor bands যোগ করা হয়েছে।
- Ocean shader-এ layered waves, changing water color এবং subtle foam highlights যোগ করা হয়েছে।
- Car, plane ও ship primitive models-এ additional visual details যোগ করা হয়েছে।
- Car-কে initial spawn point-এর কাছে আনা হয়েছে, যাতে শুরুতেই enter করা যায়।
- Mobile HUD-এর movement/action buttons ছোট ও compact করা হয়েছে।
- Android project version 1.1.0 এবং version code 12 করা হয়েছে।

## বিদ্যমান gameplay

Player, car, plane, ship, enter/exit, vehicle controls, traffic, pedestrians, mission, save/load এবং bomb-drop systems source project-এ রাখা হয়েছে।

## QA সীমাবদ্ধতা

এই পরিবর্তনগুলো source-level implementation। এই পরিবেশে Godot executable/network access না থাকায় Godot import, runtime gameplay, Android APK/AAB export বা Oppo A76 device test চালানো যায়নি। GitHub Actions-এ Godot import ও Android build সফল হওয়ার পর APK install করে car/plane/ship enter-exit, takeoff/landing, water navigation, camera touch এবং performance হাতে পরীক্ষা করতে হবে।
