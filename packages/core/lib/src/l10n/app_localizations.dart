import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ru'), Locale('uz')];

  /// No description provided for @home.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get home;

  /// No description provided for @units.
  ///
  /// In ru, this message translates to:
  /// **'Единицы'**
  String get units;

  /// No description provided for @resources.
  ///
  /// In ru, this message translates to:
  /// **'Ресурсы'**
  String get resources;

  /// No description provided for @more.
  ///
  /// In ru, this message translates to:
  /// **'Еще'**
  String get more;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @appName.
  ///
  /// In ru, this message translates to:
  /// **'AppName'**
  String get appName;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'добро пожаловать в систему'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In ru, this message translates to:
  /// **'Ваш премиум помощник'**
  String get welcomeDescription;

  /// No description provided for @proceedButton.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get proceedButton;

  /// No description provided for @getHelp.
  ///
  /// In ru, this message translates to:
  /// **'Получить помощь'**
  String get getHelp;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в свой аккаунт чтобы продолжить'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get passwordHint;

  /// No description provided for @rememberMe.
  ///
  /// In ru, this message translates to:
  /// **'Запомнить меня'**
  String get rememberMe;

  /// No description provided for @loginButton.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get loginButton;

  /// No description provided for @telegramLogin.
  ///
  /// In ru, this message translates to:
  /// **'Войти через Telegram'**
  String get telegramLogin;

  /// No description provided for @emailRequired.
  ///
  /// In ru, this message translates to:
  /// **'Email обязателен'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In ru, this message translates to:
  /// **'Пароль обязателен'**
  String get passwordRequired;

  /// No description provided for @loginSuccessMessage.
  ///
  /// In ru, this message translates to:
  /// **'Успешный вход в систему'**
  String get loginSuccessMessage;

  /// No description provided for @noNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Нет уведомлений'**
  String get noNotifications;

  /// No description provided for @addCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить карту'**
  String get addCard;

  /// No description provided for @saveCard.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить карту'**
  String get saveCard;

  /// No description provided for @cardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер карты'**
  String get cardNumber;

  /// No description provided for @expiryDate.
  ///
  /// In ru, this message translates to:
  /// **'Срок действия (ММ/ГГ)'**
  String get expiryDate;

  /// No description provided for @invalidCardNumber.
  ///
  /// In ru, this message translates to:
  /// **'Неверный номер карты'**
  String get invalidCardNumber;

  /// No description provided for @noPaymentMethods.
  ///
  /// In ru, this message translates to:
  /// **'Нет способов оплаты'**
  String get noPaymentMethods;

  /// No description provided for @categories.
  ///
  /// In ru, this message translates to:
  /// **'Категории'**
  String get categories;

  /// No description provided for @barbershops.
  ///
  /// In ru, this message translates to:
  /// **'Парикмахерские'**
  String get barbershops;

  /// No description provided for @haveGoodDay.
  ///
  /// In ru, this message translates to:
  /// **'Хорошего дня'**
  String get haveGoodDay;

  /// No description provided for @welcomeGreeting.
  ///
  /// In ru, this message translates to:
  /// **'Добро пожаловать'**
  String get welcomeGreeting;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Профиль успешно обновлён'**
  String get profileUpdatedSuccess;

  /// No description provided for @usernameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя пользователя'**
  String get usernameLabel;

  /// No description provided for @mobileNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get mobileNumber;

  /// No description provided for @fieldRequired.
  ///
  /// In ru, this message translates to:
  /// **'Обязательное поле'**
  String get fieldRequired;

  /// No description provided for @chooseThemeMode.
  ///
  /// In ru, this message translates to:
  /// **'Выберите тему'**
  String get chooseThemeMode;

  /// No description provided for @deviceMode.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get deviceMode;

  /// No description provided for @darkMode.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная тема'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In ru, this message translates to:
  /// **'Светлая тема'**
  String get lightMode;

  /// No description provided for @retryButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить попытку'**
  String get retryButton;

  /// No description provided for @paymentMethodsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Способы оплаты'**
  String get paymentMethodsTitle;

  /// No description provided for @addNewCard.
  ///
  /// In ru, this message translates to:
  /// **'Добавить новую карту'**
  String get addNewCard;

  /// No description provided for @expiresLabel.
  ///
  /// In ru, this message translates to:
  /// **'Срок действия'**
  String get expiresLabel;

  /// No description provided for @loginViaEmail.
  ///
  /// In ru, this message translates to:
  /// **'Войти через email'**
  String get loginViaEmail;

  /// No description provided for @otpLoginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход по коду'**
  String get otpLoginTitle;

  /// No description provided for @otpEnterCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите код из Telegram-бота'**
  String get otpEnterCodeHint;

  /// No description provided for @getCodeViaTelegram.
  ///
  /// In ru, this message translates to:
  /// **'Получить код (Telegram)'**
  String get getCodeViaTelegram;

  /// No description provided for @telegramAppNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть приложение Telegram'**
  String get telegramAppNotFound;

  /// No description provided for @otpCodeRequired.
  ///
  /// In ru, this message translates to:
  /// **'Требуется код подтверждения'**
  String get otpCodeRequired;

  /// No description provided for @goBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get goBack;

  /// No description provided for @saveButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveButton;

  /// No description provided for @notificationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notificationsTitle;

  /// No description provided for @otpCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код подтверждения'**
  String get otpCodeLabel;

  /// No description provided for @noCategoriesFound.
  ///
  /// In ru, this message translates to:
  /// **'Категории не найдены'**
  String get noCategoriesFound;

  /// No description provided for @noActiveBarbershops.
  ///
  /// In ru, this message translates to:
  /// **'Нет активных парикмахерских'**
  String get noActiveBarbershops;

  /// No description provided for @upcomingAppointmentsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Предстоящие записи'**
  String get upcomingAppointmentsTitle;

  /// No description provided for @noUpcomingAppointments.
  ///
  /// In ru, this message translates to:
  /// **'Нет предстоящих записей'**
  String get noUpcomingAppointments;

  /// No description provided for @unknownBusiness.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестная компания'**
  String get unknownBusiness;

  /// No description provided for @firstNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия'**
  String get lastNameLabel;

  /// No description provided for @occupationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Профессия'**
  String get occupationLabel;

  /// No description provided for @addressesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Адреса'**
  String get addressesTitle;

  /// No description provided for @accountSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'АККАУНТ'**
  String get accountSectionTitle;

  /// No description provided for @supportSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'ПОДДЕРЖКА'**
  String get supportSectionTitle;

  /// No description provided for @helpCenterTitle.
  ///
  /// In ru, this message translates to:
  /// **'Центр помощи'**
  String get helpCenterTitle;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @clearAll.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get clearAll;

  /// No description provided for @clearAllNotificationsConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены, что хотите удалить все уведомления?'**
  String get clearAllNotificationsConfirm;

  /// No description provided for @markedAsRead.
  ///
  /// In ru, this message translates to:
  /// **'Уведомление отмечено как прочитанное'**
  String get markedAsRead;

  /// No description provided for @allNotificationsCleared.
  ///
  /// In ru, this message translates to:
  /// **'Все уведомления очищены'**
  String get allNotificationsCleared;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @filterUnread.
  ///
  /// In ru, this message translates to:
  /// **'Непрочитанные'**
  String get filterUnread;

  /// No description provided for @filterRead.
  ///
  /// In ru, this message translates to:
  /// **'Прочитанные'**
  String get filterRead;

  /// No description provided for @noItems.
  ///
  /// In ru, this message translates to:
  /// **'Нет данных'**
  String get noItems;

  /// No description provided for @pageNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Страница не найдена'**
  String get pageNotFound;

  /// No description provided for @noInternetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к интернету'**
  String get noInternetTitle;

  /// No description provided for @noInternetSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте подключение к интернету'**
  String get noInternetSubtitle;

  /// No description provided for @defaultUserName.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь'**
  String get defaultUserName;

  /// No description provided for @cardDeletedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Карта удалена'**
  String get cardDeletedSuccess;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
