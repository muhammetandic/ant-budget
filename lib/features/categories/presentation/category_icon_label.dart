import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Screen-reader label of an icon swatch, in the UI language.
///
/// The icon picker is otherwise only colour and shape: without this name a
/// screen reader announces an unlabelled tap target.
String categoryIconLabel(AppLocalizations l10n, CategoryIcon icon) =>
    switch (icon) {
      CategoryIcon.groceries => l10n.categoryIconGroceries,
      CategoryIcon.transport => l10n.categoryIconTransport,
      CategoryIcon.dining => l10n.categoryIconDining,
      CategoryIcon.shopping => l10n.categoryIconShopping,
      CategoryIcon.bills => l10n.categoryIconBills,
      CategoryIcon.health => l10n.categoryIconHealth,
      CategoryIcon.entertainment => l10n.categoryIconEntertainment,
      CategoryIcon.salary => l10n.categoryIconSalary,
      CategoryIcon.home => l10n.categoryIconHome,
      CategoryIcon.education => l10n.categoryIconEducation,
      CategoryIcon.travel => l10n.categoryIconTravel,
      CategoryIcon.pets => l10n.categoryIconPets,
      CategoryIcon.gifts => l10n.categoryIconGifts,
      CategoryIcon.sports => l10n.categoryIconSports,
      CategoryIcon.coffee => l10n.categoryIconCoffee,
      CategoryIcon.car => l10n.categoryIconCar,
      CategoryIcon.phone => l10n.categoryIconPhone,
      CategoryIcon.clothes => l10n.categoryIconClothes,
      CategoryIcon.beauty => l10n.categoryIconBeauty,
      CategoryIcon.childcare => l10n.categoryIconChildcare,
      CategoryIcon.insurance => l10n.categoryIconInsurance,
      CategoryIcon.investments => l10n.categoryIconInvestments,
      CategoryIcon.donations => l10n.categoryIconDonations,
      CategoryIcon.cash => l10n.categoryIconCash,
      CategoryIcon.fuel => l10n.categoryIconFuel,
      CategoryIcon.internet => l10n.categoryIconInternet,
      CategoryIcon.furniture => l10n.categoryIconFurniture,
      CategoryIcon.music => l10n.categoryIconMusic,
      CategoryIcon.tools => l10n.categoryIconTools,
      CategoryIcon.other => l10n.categoryIconOther,
    };
