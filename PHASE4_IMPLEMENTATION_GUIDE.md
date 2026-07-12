# 🚀 **PHASE 4: ADVANCED FEATURES - GUIDE COMPLET**

## 📋 Vue d'ensemble

Phase 4 ajoute:
- ✅ Authentification complète (Login/Signup)
- ✅ Leaderboards (Famille + Global)
- ✅ Achievements avec progression
- ✅ Boss Battle avancée
- ✅ Notifications push (Firebase FCM)
- ✅ UI/UX améliorée

**Durée estimée:** 2-3 heures

---

## 📁 **ÉTAPE 1: PLACER LES FICHIERS DART**

### 1.1 Créer la structure

```bash
cd D:\...\homequestoria_package\app\lib\src

# Services
cd services
# (Ajouter les nouveaux services)

# Screens
cd ../features

# Login/Signup
mkdir -p auth/screens
mkdir -p leaderboard/screens
mkdir -p achievements/screens
```

### 1.2 Placer les services (7 nouveaux)

```
lib/src/services/
├── quest_service.dart (Phase 3)
├── reward_service.dart (Phase 3)
├── boss_service.dart (Phase 3)
├── skill_service.dart (Phase 3)
├── family_service.dart (Phase 3)
├── auth_service.dart ✨ (NEW)
├── leaderboard_service.dart ✨ (NEW)
├── achievements_service.dart ✨ (NEW)
└── notifications_service.dart ✨ (NEW)
```

### 1.3 Placer les écrans (5 nouveaux)

```
lib/src/features/
├── dashboard/screens/dashboard_screen.dart (Phase 2)
├── skills/screens/skills_screen.dart (Phase 2)
├── boss/screens/boss_screen.dart (Phase 2)
│   └── advanced_boss_screen.dart ✨ (NEW - remplacer)
├── family/screens/family_screen.dart (Phase 2)
├── settings/screens/settings_screen.dart (Phase 2)
├── auth/screens/ ✨ (NEW)
│   ├── login_screen.dart ✨
│   └── signup_screen.dart ✨
├── leaderboard/screens/ ✨ (NEW)
│   └── leaderboard_screen.dart ✨
└── achievements/screens/ ✨ (NEW)
    └── achievements_screen.dart ✨
```

### 1.4 Remplacer providers.dart

```bash
# Télécharger PHASE4_providers.dart
# Remplacer lib/src/providers/providers.dart
```

---

## 🔐 **ÉTAPE 2: CONFIGURER SUPABASE AUTH**

### 2.1 Activer l'authentification par email

Dans Supabase Dashboard:

```
1. Aller à "Authentication" → "Providers"
2. Cliquer sur "Email"
3. Activer "Email/Password"
4. Garder les paramètres par défaut
5. Sauvegarder
```

### 2.2 Créer la table achievements_unlocked

Dans Supabase SQL Editor:

```sql
CREATE TABLE achievements_unlocked (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  member_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  family_id uuid NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  achievement_id text NOT NULL,
  
  unlocked_at timestamp with time zone DEFAULT now(),
  created_at timestamp with time zone DEFAULT now()
);

CREATE INDEX idx_achievements_member ON achievements_unlocked(member_id);
CREATE INDEX idx_achievements_family ON achievements_unlocked(family_id);
```

### 2.3 Ajouter RLS policies

```sql
ALTER TABLE achievements_unlocked ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own achievements"
  ON achievements_unlocked FOR SELECT
  USING (member_id = auth.uid());

CREATE POLICY "Users can read family achievements"
  ON achievements_unlocked FOR SELECT
  USING (
    family_id IN (SELECT family_id FROM profiles WHERE id = auth.uid())
  );
```

---

## 🔌 **ÉTAPE 3: METTRE À JOUR LE ROUTER**

### 3.1 Ajouter les routes d'authentification

Fichier: `lib/src/core/router/app_router.dart`

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Importer les screens
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/leaderboard/screens/leaderboard_screen.dart';
import '../features/achievements/screens/achievements_screen.dart';
import '../features/boss/screens/advanced_boss_screen.dart';
import '../features/skills/screens/skills_screen.dart';
import '../features/family/screens/family_screen.dart';
import '../features/settings/screens/settings_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',  // ← Changer en /login
  routes: [
    // Auth routes
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),

    // Main app routes
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/leaderboard/:familyId',
      builder: (context, state) => LeaderboardScreen(
        familyId: state.pathParameters['familyId']!,
      ),
    ),
    GoRoute(
      path: '/achievements/:memberId',
      builder: (context, state) => AchievementsScreen(
        memberId: state.pathParameters['memberId']!,
      ),
    ),
    GoRoute(
      path: '/boss/:familyId',
      builder: (context, state) => AdvancedBossScreen(
        familyId: state.pathParameters['familyId']!,
      ),
    ),
    GoRoute(
      path: '/skills',
      builder: (context, state) => const SkillsScreen(),
    ),
    GoRoute(
      path: '/family',
      builder: (context, state) => const FamilyScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
```

---

## 📲 **ÉTAPE 4: CONFIGURER FIREBASE NOTIFICATIONS**

### 4.1 Télécharger google-services.json

```
1. Aller à Firebase Console
2. Projet "homequestoria"
3. Cliquer "Settings" → "Your apps"
4. Sélectionner Android
5. Télécharger google-services.json
6. Placer dans: android/app/
```

### 4.2 Ajouter firebase_messaging à pubspec.yaml

```yaml
dependencies:
  firebase_messaging: ^14.6.0  # ← Décommenter
```

### 4.3 Initialiser dans main.dart

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'services/notifications_service.dart';

Future<void> main() async {
  // ... autres initialisations
  
  // Initialiser Firebase notifications
  await NotificationsService.initialize();
  
  runApp(const HomequestoriaApp());
}
```

---

## 🎮 **ÉTAPE 5: TESTER LES FEATURES**

### 5.1 Test Login/Signup

```
1. Lancer: flutter run -d chrome
2. Voir l'écran Login
3. Cliquer "Sign Up"
4. Créer compte (email + password)
5. Voir le Dashboard
✅ Connexion fonctionne
```

### 5.2 Test Leaderboards

```
1. Dashboard → Cliquer "Leaderboard"
2. Voir classement famille
3. Cliquer tab "Global"
4. Voir classement global
✅ Leaderboards fonctionnent
```

### 5.3 Test Achievements

```
1. Dashboard → Cliquer "Achievements"
2. Voir les achievements disponibles
3. Voir la progression
4. Complétez une quest
5. Achievement se débloque
✅ Achievements fonctionnent
```

### 5.4 Test Boss Battle Avancé

```
1. Aller à Boss screen
2. Voir les 3 types d'attaque
3. Cliquer "Basic Attack"
4. Voir dégâts appliqués
5. Boss HP décrémente
✅ Boss Battle avancé fonctionne
```

### 5.5 Test Notifications

```
1. Complétez une quest
2. Voir notification push
3. Cliquer sur notification
4. Naviguer vers la page adéquate
✅ Notifications fonctionnent
```

---

## 🔧 **DÉPANNAGE**

### Erreur: "LoginScreen not found"

**Cause:** Router mal configuré  
**Solution:** Vérifier les imports et routes dans app_router.dart

### Erreur: "firebase_messaging not available"

**Cause:** Pas d'app Android/iOS  
**Solution:** Ajouter `--web` à flutter run

### Erreur: "Authentication failed"

**Cause:** Supabase auth pas activé  
**Solution:** Vérifier que Email/Password est activé dans Supabase

### Erreur: "achievements_unlocked table not found"

**Cause:** Migration SQL pas exécutée  
**Solution:** Exécuter la SQL dans Supabase SQL Editor

---

## ✅ **CHECKLIST PHASE 4**

```
☐ Services auth, leaderboard, achievements, notifications placés
☐ Écrans login, signup, leaderboard, achievements créés
☐ Boss screen remplacé par advanced version
☐ providers.dart remplacé
☐ Routes ajoutées au router
☐ Supabase auth activé
☐ Table achievements_unlocked créée
☐ RLS policies ajoutées
☐ firebase_messaging configuré
☐ NotificationsService initialisé
☐ flutter run fonctionne
☐ Login/Signup fonctionne
☐ Leaderboards fonctionnent
☐ Achievements fonctionnent
☐ Boss Battle avancé fonctionne
☐ Notifications push reçues
```

---

## 📊 **FEATURES APRÈS PHASE 4**

```
✅ Authentification Email/Password
✅ Leaderboards Famille + Global
✅ Achievements (12 types)
✅ Boss Battle avec 3 types d'attaque
✅ Notifications Push
✅ Profile utilisateur
✅ Progression visible
✅ Récompenses XP/Gold
✅ Système de niveaux
✅ Compétences progressives
✅ Family management
✅ Invitations
```

---

## 🎉 **RÉSULTAT FINAL PHASE 4**

Après Phase 4, vous avez une app complète avec:
- 🔐 Auth système
- 🏆 Leaderboards
- ⭐ Achievements
- ⚔️ Boss battles
- 📱 Notifications
- 📊 Progression tracking
- 👨‍👩‍👧‍👦 Family system

**L'app est maintenant fonctionnelle et jouable!**

---

## 🚀 **PROCHAINES PHASES**

**Phase 5: Polish & Animations**
- Transitions fluides
- Sons et musique
- Animations wow
- Dark mode

**Phase 6: Testing**
- Tests unitaires
- Tests d'intégration
- Beta testing

**Phase 7: Deployment**
- Build APK
- App Store / Google Play
- Web deployment

---

**Vous avez terminé Phase 4!** 🎉

Passez à **Phase 5: Polish** quand prêt! 🚀
