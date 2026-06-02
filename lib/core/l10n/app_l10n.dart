import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/settings/settings_cubit.dart';

/// Thin in-app localisation helper.
///
/// Usage inside build():
///   final l = AppL10n.of(context);
///   Text(l.welcomeBack)
///
/// The whole app rebuilds on language change (SettingsCubit → MaterialApp
/// BlocBuilder), so context.read is safe here — no need for context.watch.
class AppL10n {
  final String _lang;
  const AppL10n._(this._lang);

  static AppL10n of(BuildContext context) =>
      AppL10n._(context.read<SettingsCubit>().state.language);

  String _t(Map<String, String> map) => map[_lang] ?? map['en']!;

  // ── Auth ──────────────────────────────────────────────────────────────────

  String get welcomeBack => _t({
        'en': 'Welcome back 👋',
        'hi': 'वापस आपका स्वागत है 👋',
        'ta': 'மீண்டும் வரவேற்கிறோம் 👋',
        'te': 'తిరిగి స్వాగతం 👋',
      });

  String get signInSubtitle => _t({
        'en': 'Sign in to order from your favourite spots.',
        'hi': 'अपने पसंदीदा रेस्तरां से ऑर्डर करने के लिए लॉग इन करें।',
        'ta': 'உங்கள் பிடித்த இடங்களில் இருந்து ஆர்டர் செய்ய உள்நுழைக.',
        'te': 'మీకు ఇష్టమైన చోట్ల నుండి ఆర్డర్ చేయడానికి సైన్ ఇన్ చేయండి.',
      });

  String get emailLabel => _t({
        'en': 'Email',
        'hi': 'ईमेल',
        'ta': 'மின்னஞ்சல்',
        'te': 'ఇమెయిల్',
      });

  String get passwordLabel => _t({
        'en': 'Password',
        'hi': 'पासवर्ड',
        'ta': 'கடவுச்சொல்',
        'te': 'పాస్వర్డ్',
      });

  String get forgotPassword => _t({
        'en': 'Forgot password?',
        'hi': 'पासवर्ड भूल गए?',
        'ta': 'கடவுச்சொல் மறந்துவிட்டதா?',
        'te': 'పాస్వర్డ్ మర్చిపోయారా?',
      });

  String get signIn => _t({
        'en': 'Sign In',
        'hi': 'लॉग इन करें',
        'ta': 'உள்நுழைக',
        'te': 'సైన్ ఇన్',
      });

  String get noAccount => _t({
        'en': "Don't have an account? ",
        'hi': 'खाता नहीं है? ',
        'ta': 'கணக்கு இல்லையா? ',
        'te': 'ఖాతా లేదా? ',
      });

  String get signUp => _t({
        'en': 'Sign up',
        'hi': 'साइन अप करें',
        'ta': 'பதிவு செய்க',
        'te': 'సైన్ అప్',
      });

  String get orContinueWith => _t({
        'en': 'or continue with',
        'hi': 'या इससे जारी रखें',
        'ta': 'அல்லது தொடரவும்',
        'te': 'లేదా దీనితో కొనసాగండి',
      });

  // ── Home ──────────────────────────────────────────────────────────────────

  String get deliverTo => _t({
        'en': 'Deliver to',
        'hi': 'यहाँ डिलीवर करें',
        'ta': 'டெலிவரி இடம்',
        'te': 'డెలివరీ చేయండి',
      });

  String get whatToEat => _t({
        'en': 'What would you like\nto eat today?',
        'hi': 'आज आप क्या\nखाना चाहेंगे?',
        'ta': 'இன்று நீங்கள்\nஎன்ன சாப்பிட விரும்புகிறீர்கள்?',
        'te': 'ఈరోజు మీరు\nఏమి తినాలనుకుంటున్నారు?',
      });

  String get searchHint => _t({
        'en': 'Search restaurants or dishes',
        'hi': 'रेस्तरां या व्यंजन खोजें',
        'ta': 'உணவகங்கள் அல்லது உணவுகளை தேடுங்கள்',
        'te': 'రెస్టారెంట్లు లేదా వంటకాలు వెతకండి',
      });

  // ── Cart ──────────────────────────────────────────────────────────────────

  String get yourCart => _t({
        'en': 'Your Cart',
        'hi': 'आपकी कार्ट',
        'ta': 'உங்கள் கார்ட்',
        'te': 'మీ కార్ట్',
      });

  String get cartEmpty => _t({
        'en': 'Your cart is empty',
        'hi': 'आपकी कार्ट खाली है',
        'ta': 'உங்கள் கார்ட் காலியாக உள்ளது',
        'te': 'మీ కార్ట్ ఖాళీగా ఉంది',
      });

  String get subtotal => _t({
        'en': 'Subtotal',
        'hi': 'उपयोग',
        'ta': 'உపதொகை',
        'te': 'సబ్‌టోటల్',
      });

  String get deliveryFee => _t({
        'en': 'Delivery fee',
        'hi': 'डिलीवरी शुल्क',
        'ta': 'டெலிவரி கட்டணம்',
        'te': 'డెలివరీ రుసుము',
      });

  String get total => _t({
        'en': 'Total',
        'hi': 'कुल',
        'ta': 'மொத்தம்',
        'te': 'మొత్తం',
      });

  String get checkoutBtn => _t({
        'en': 'Checkout',
        'hi': 'चेकआउट करें',
        'ta': 'செக்அவுட்',
        'te': 'చెక్అవుట్',
      });

  // ── Checkout ──────────────────────────────────────────────────────────────

  String get deliveryAddress => _t({
        'en': 'Delivery Address',
        'hi': 'डिलीवरी पता',
        'ta': 'டெலிவரி முகவரி',
        'te': 'డెలివరీ చిరునామా',
      });

  String get paymentMethod => _t({
        'en': 'Payment Method',
        'hi': 'भुगतान विधि',
        'ta': 'கட்டண முறை',
        'te': 'చెల్లింపు పద్ధతి',
      });

  String get orderSummary => _t({
        'en': 'Order Summary',
        'hi': 'ऑर्डर सारांश',
        'ta': 'ஆர்டர் சுருக்கம்',
        'te': 'ఆర్డర్ సారాంశం',
      });

  String get placeOrder => _t({
        'en': 'Place Order',
        'hi': 'ऑर्डर दें',
        'ta': 'ஆர்டர் செய்',
        'te': 'ఆర్డర్ చేయండి',
      });

  // ── Orders ────────────────────────────────────────────────────────────────

  String get myOrders => _t({
        'en': 'My Orders',
        'hi': 'मेरे ऑर्डर',
        'ta': 'என் ஆர்டர்கள்',
        'te': 'నా ఆర్డర్లు',
      });

  String get noOrders => _t({
        'en': 'No orders yet',
        'hi': 'अभी कोई ऑर्डर नहीं',
        'ta': 'இன்னும் ஆர்டர்கள் இல்லை',
        'te': 'ఇంకా ఆర్డర్లు లేవు',
      });

  String get noOrdersSub => _t({
        'en': 'Your order history will appear here',
        'hi': 'आपका ऑर्डर इतिहास यहाँ दिखेगा',
        'ta': 'உங்கள் ஆர்டர் வரலாறு இங்கே தோன்றும்',
        'te': 'మీ ఆర్డర్ చరిత్ర ఇక్కడ కనిపిస్తుంది',
      });

  // ── Profile ───────────────────────────────────────────────────────────────

  String get settings => _t({
        'en': 'Settings',
        'hi': 'सेटिंग्स',
        'ta': 'அமைப்புகள்',
        'te': 'సెట్టింగ్లు',
      });

  String get logout => _t({
        'en': 'Log out',
        'hi': 'लॉग आउट',
        'ta': 'வெளியேறு',
        'te': 'లాగ్ అవుట్',
      });
}
