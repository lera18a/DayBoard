import 'package:day_board/core/domain/interest.dart';
import 'package:day_board/l10n/app_localizations.dart';

extension InterestL10n on Interest {
  String label(AppLocalizations l10n) {
    return switch (this) {
      Interest.technology => l10n.interestTechnology,
      Interest.business => l10n.interestBusiness,
      Interest.science => l10n.interestScience,
      Interest.health => l10n.interestHealth,
      Interest.sports => l10n.interestSports,
      Interest.entertainment => l10n.interestEntertainment,
      Interest.politics => l10n.interestPolitics,
      Interest.world => l10n.interestWorld,
      Interest.finance => l10n.interestFinance,
      Interest.lifestyle => l10n.interestLifestyle,
      Interest.food => l10n.interestFood,
      Interest.gaming => l10n.interestGaming,
    };
  }
}
