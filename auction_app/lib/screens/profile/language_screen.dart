import 'package:flutter/material.dart';

class LanguageOption {
  final String name;
  final String nativeName;
  final String languageCode;
  final String countryCode;

  const LanguageOption({
    required this.name,
    required this.nativeName,
    required this.languageCode,
    required this.countryCode,
  });

  String get flag {
    switch (countryCode) {
      case 'US':
        return '🇺🇸';
      case 'UG':
        return '🇺🇬';
      case 'KE':
        return '🇰🇪';
      case 'FR':
        return '🇫🇷';
      case 'ES':
        return '🇪🇸';
      case 'TZ':
        return '🇹🇿';
      case 'SA':
        return '🇸🇦';
      case 'CN':
        return '🇨🇳';
      case 'GB':
        return '🇬🇧';
      default:
        return '🌐';
    }
  }
}

class LanguageScreen extends StatefulWidget {
  final String currentLanguageCode;
  final ValueChanged<LanguageOption>? onLanguageSelected;

  const LanguageScreen({
    super.key,
    this.currentLanguageCode = 'en',
    this.onLanguageSelected,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late String _selectedLanguageCode;
  late String _selectedCountryCode;
  final TextEditingController _searchController = TextEditingController();

  final List<LanguageOption> _languages = const [
    LanguageOption(
      name: 'English',
      nativeName: 'English',
      languageCode: 'en',
      countryCode: 'US',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedLanguageCode = widget.currentLanguageCode;
    _selectedCountryCode = widget.currentLanguageCode == 'en_GB' ? 'GB' : 'US';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LanguageOption> get _filteredLanguages {
    final query = _searchController.text.toLowerCase().trim();

    if (query.isEmpty) {
      return _languages;
    }

    return _languages.where((language) {
      return language.name.toLowerCase().contains(query) ||
          language.nativeName.toLowerCase().contains(query);
    }).toList();
  }

  void _applyLanguage() {
    final selectedLanguage = _languages.firstWhere(
      (language) =>
          language.languageCode == _selectedLanguageCode &&
          language.countryCode == _selectedCountryCode,
    );

    widget.onLanguageSelected?.call(selectedLanguage);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${selectedLanguage.name} selected'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context, selectedLanguage);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Language',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.translate_rounded,
                        size: 32,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Choose your language',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select the language you prefer to use '
                        'when navigating the application.',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textTheme.bodyMedium?.color
                              ?.withValues(alpha: 0.7),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Search
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search language...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'AVAILABLE LANGUAGES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 12),

                // Language list
                ..._filteredLanguages.map((language) {
                  final isSelected =
                      _selectedLanguageCode == language.languageCode;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        setState(() {
                          _selectedLanguageCode = language.languageCode;
                          _selectedCountryCode = language.countryCode;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary.withValues(alpha: 0.07)
                              : theme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? colors.primary
                                : theme.dividerColor.withValues(alpha: 0.2),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              language.flag,
                              style: const TextStyle(fontSize: 28),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    language.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    language.nativeName,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: theme.textTheme.bodyMedium
                                          ?.color
                                          ?.withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                color: colors.primary,
                                size: 24,
                              )
                            else
                              Icon(
                                Icons.radio_button_unchecked_rounded,
                                color: theme.disabledColor,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                if (_filteredLanguages.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 45,
                          color: theme.disabledColor,
                        ),
                        const SizedBox(height: 12),
                        const Text('No languages found'),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                Text(
                  'Your language preference will be used '
                  'for the application interface.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodyMedium?.color
                        ?.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),

          // Bottom button
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _applyLanguage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Apply Language',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
