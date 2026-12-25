enum ItemCategory {
  architecture('ARCHITECTURE', 'Architectural Wonders', 'Architecture', ['builtBy', 'architecturalStyle', 'constructionPeriod']),
  dance('DANCE', 'Traditional Dance', 'Dance', ['danceType', 'costumeDetails']),
  fineArts('FINE_ARTS', 'Fine Arts & Crafts', 'FineArts', ['artMedium', 'historicalOrigin']),
  clothing('CLOTHING', 'Traditional Clothing', 'Clothing', ['garmentType', 'material', 'wearingOccasion']),
  festivals('FESTIVALS', 'Festivals & Ceremonies', 'Festivals', ['seasonOrDate']),
  cuisine('CUISINE', 'Khmer Cuisine', 'Cuisine', ['flavorProfile']),
  instruments('INSTRUMENTS', 'Traditional Instruments', 'Instruments', ['instrumentFamily', 'ensembleType', 'playingMethod']),
  martialArts('MARTIAL_ARTS', 'Martial Arts & Sports', 'MartialArts', ['discipline', 'origin']),
  literature('LITERATURE', 'Language & Literature', 'Literature', ['literaryForm', 'writtenIn']),
  beliefs('BELIEFS', 'Beliefs & Customs', 'Customs', ['practiceType', 'whenPracticed', 'meaning']);

  const ItemCategory(this.key, this.label, this.detailsType, this.requiredDetails);

  final String key;
  final String label;
  final String detailsType;
  final List<String> requiredDetails;

  static ItemCategory? fromKey(String? key) {
    for (final c in values) {
      if (c.key == key?.toUpperCase()) return c;
    }
    return null;
  }

  Map<String, Object> detailsTemplate() => {
        'type': detailsType,
        for (final field in requiredDetails) field: '',
        if (this == festivals) 'durationDays': 1,
      };
}

enum RecordCategory { festival, food, craft, dance, music, site, custom, other }
