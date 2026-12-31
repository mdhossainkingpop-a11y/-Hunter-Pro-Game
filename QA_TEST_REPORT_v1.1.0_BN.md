# WORLD LIFE 3D v1.1.0 — Static QA Report

## Static checks সম্পন্ন
- ZIP archive integrity: PASS
- GDScript source delimiter-count sanity check: PASS
- `res://` resource path existence check: PASS
- Project main scene path: PASS
- Project version 1.1.0 এবং export version code 12: PASS
- GitHub Actions workflow YAML parse: PASS
- Workflow-এর embedded Bash script syntax (`bash -n`): PASS

## Source changes
- Humanoid player visual, movement bob/sway এবং touch camera orbit
- Terrain vertex color, city facade details এবং ocean shader update
- Car, plane ও ship visual details
- Compact mobile HUD

## Runtime status: NOT RUN
এই environment-এ Godot 4.x executable নেই এবং GitHub download host DNS resolve হয়নি। তাই Godot parser/import, gameplay, physics, APK/AAB export বা physical Android device testing করা হয়নি। Static QA pass-কে runtime QA pass হিসেবে গণ্য করা যাবে না।

## Play Store target API warning
এই ZIP-এর CI workflow Godot 4.4.1-এর documented Android SDK setup অনুযায়ী API 34 দিয়ে QA build তৈরি করে। Google Play-এর 31 August 2026 থেকে কার্যকর নীতিতে নতুন app এবং update জমা দিতে API 36 বা তার বেশি target করতে হয়। তাই এই workflow-এর API 34 AAB **Play Store submission-ready নয়**। API 36-এর জন্য Godot Android export toolchain/template upgrade এবং পুনরায় CI verification প্রয়োজন।
