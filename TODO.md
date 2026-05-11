# TODO: Implement Dark and Light Themes with Settings Switch

## Information Gathered
- main.dart: Stateful MyApp with theme management implemented.
- settings_app.dart: Theme switch UI added to ACCOUNT & PERSONALIZATION section.
- Many pages updated to use Theme.of(context) instead of hardcoded colors.
- profile_page.dart, edit_profile.dart, homepage.dart, search_page.dart updated.
- Other pages may still have hardcoded themes.

## Plan
1. ✅ Modify main.dart to make MyApp stateful with theme state management (bool isDark, ThemeData light/dark).
2. ✅ Add theme switch UI to settings_app.dart in the ACCOUNT & PERSONALIZATION section.
3. 🔄 Update all pages to remove local ThemeData and use inherited theme.
4. 🔄 Update navigation to pass theme params (isDark, toggleTheme) to pages that need them.
5. 🔄 Ensure theme persists (optional: add shared preferences for persistence).

## Dependent Files to be Edited
- ✅ lib/main.dart
- ✅ lib/pages/settings_app.dart
- 🔄 lib/pages/login_page.dart (already uses theme colors)
- 🔄 lib/pages/sign_up.dart (already uses theme colors)
- ✅ lib/pages/edit_profile.dart
- 🔄 lib/pages/Change_password.dart
- ✅ lib/pages/homepage.dart
- ✅ lib/pages/profile_page.dart
- ✅ lib/pages/search_page.dart
- 🔄 Any other pages with hardcoded themes (favourites.dart, place_details.dart, etc.)

## Followup Steps
- 🔄 Test theme switching in settings.
- 🔄 Verify all pages update colors correctly.
- 🔄 Add theme persistence if needed.
