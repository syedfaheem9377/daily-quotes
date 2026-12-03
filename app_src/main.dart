import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------
// ADS: debug mode mein Google ke TEST IDs, release build mein tumhare REAL IDs.
// Isse galti se apne ads pe click nahi hoga (account ban se bachav).
// ---------------------------------------------------------------
class AdIds {
  // REAL (release build)
  static const _realBanner = 'ca-app-pub-9840466659591002/4424676063';
  static const _realInterstitial = 'ca-app-pub-9840466659591002/3762331084';
  // TEST (debug build) - Google ke official test IDs
  static const _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  static String get banner => kReleaseMode ? _realBanner : _testBanner;
  static String get interstitial =>
      kReleaseMode ? _realInterstitial : _testInterstitial;
}

class AdManager {
  static InterstitialAd? _ad;
  static int _count = 0;
  static const int showEvery = 4; // har 4 "Naya Quote" tap ke baad ad

  static void load() {
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _ad = ad,
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  static void countAction() {
    _count++;
    final ad = _ad;
    if (_count % showEvery == 0 && ad != null) {
      _ad = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          load();
        },
        onAdFailedToShowFullScreenContent: (a, e) {
          a.dispose();
          load();
        },
      );
      ad.show();
    }
  }
}

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});
  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _banner = BannerAd(
      size: AdSize.banner,
      adUnitId: AdIds.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _banner = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _banner == null) return const SizedBox(height: 50);
    return SizedBox(
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }
}

// ---------------------------------------------------------------
// QUOTES - yahan aur quotes add kar sakte ho
// ---------------------------------------------------------------
const List<String> quotes = [
  'Chhote kadam bhi manzil tak le jaate hain, bas rukna mat.',
  'Aaj ka din dobara nahi aayega, isse kuch khaas bana lo.',
  'Mushkilein wahi aati hain jo tum sambhal sakte ho.',
  'Sabr rakho, waqt sabke badalta hai.',
  'Jo tum soch sakte ho, wo tum kar sakte ho.',
  'Haar tab hoti hai jab tum koshish chhod dete ho.',
  'Khud pe yakeen sabse bada hunar hai.',
  'Kal ki fikar chhodo, aaj ka kaam karo.',
  'Mehnat ki awaaz nahi hoti, par naam zaroor hota hai.',
  'Gir ke uthna hi asli kamyabi hai.',
  'Apne sapno ko itna bada rakho ki neend udd jaaye.',
  'Shukar karna seekh lo, khushi khud aa jaayegi.',
  'Achhe log mushkil waqt mein hi pehchane jaate hain.',
  'Zindagi mein sukoon chahiye toh dusron se muqabla band karo.',
  'Jo mil gaya uski qadar karo, jo nahi mila uska intezaar karo.',
  'Waqt ki qeemat samjho, ye paisa se zyada keemti hai.',
  'Seekhna kabhi band mat karo, har din kuch naya sikho.',
  'Muskurahat sabse sasti dawai hai.',
  'Badlav bahar se nahi, andar se shuru hota hai.',
  'Jis din dar khatam ho gaya, us din jeet shuru ho jaati hai.',
  'Rasta lamba ho toh kya, chalna toh hai hi.',
  'Aaj ki mehnat kal ka sukoon hai.',
  'Sachchai ki raah mushkil hai, par manzil pakki hai.',
  'Dusron ki madad karo, rab tumhari madad karega.',
  'Chhoti si koshish roz karo, bada badlav aayega.',
  'Ghamand insaan ko girata hai, sabr usse uthata hai.',
  'Positive socho, positive hi hoga.',
  'Har subah ek naya mauka lekar aati hai.',
  'Rishte nibhane se bante hain, sirf kehne se nahi.',
  'Apna best do, baaki upar wale pe chhod do.',
  'Zindagi ek hi hai, dil khol ke jee lo.',
  'Jo tumhe girane aaya, usse bhi uthna sikha do.',
  'Khamoshi kabhi kabhi sabse bada jawab hoti hai.',
  'Sapne wo nahi jo sote waqt aayein, sapne wo hain jo sone na dein.',
];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const DailyQuotesApp());
}

class DailyQuotesApp extends StatelessWidget {
  const DailyQuotesApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Quotes by Faheem',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C4CF1),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  late int _index;
  Set<int> _favs = {};
  SharedPreferences? _prefs;

  static int _todayIndex() {
    final days = DateTime.now().difference(DateTime(2024)).inDays;
    return days % quotes.length;
  }

  @override
  void initState() {
    super.initState();
    _index = _todayIndex();
    AdManager.load();
    _loadFavs();
  }

  Future<void> _loadFavs() async {
    _prefs = await SharedPreferences.getInstance();
    final list = _prefs!.getStringList('favs') ?? [];
    if (mounted) setState(() => _favs = list.map(int.parse).toSet());
  }

  void _toggleFav(int i) {
    setState(() {
      if (!_favs.remove(i)) _favs.add(i);
    });
    _prefs?.setStringList('favs', _favs.map((e) => e.toString()).toList());
  }

  void _newQuote() {
    int n;
    do {
      n = Random().nextInt(quotes.length);
    } while (n == _index && quotes.length > 1);
    setState(() => _index = n);
    AdManager.countAction();
  }

  void _share(int i) {
    Share.share('"${quotes[i]}"\n\n- Daily Quotes by Faheem');
  }

  void _copy(int i) {
    Clipboard.setData(ClipboardData(text: quotes[i]));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copy ho gaya'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _TodayPage(
        index: _index,
        isFav: _favs.contains(_index),
        onFav: () => _toggleFav(_index),
        onNew: _newQuote,
        onShare: () => _share(_index),
        onCopy: () => _copy(_index),
      ),
      _FavPage(
        favs: _favs.toList()..sort(),
        onRemove: _toggleFav,
        onShare: _share,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Quotes'),
        centerTitle: true,
      ),
      body: pages[_tab],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdWidget(),
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.format_quote), label: 'Aaj ka Quote'),
              NavigationDestination(
                  icon: Icon(Icons.favorite), label: 'Favorites'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayPage extends StatelessWidget {
  final int index;
  final bool isFav;
  final VoidCallback onFav, onNew, onShare, onCopy;
  const _TodayPage({
    required this.index,
    required this.isFav,
    required this.onFav,
    required this.onNew,
    required this.onShare,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [cs.primaryContainer, cs.secondaryContainer],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.format_quote, size: 40, color: cs.primary),
                      const SizedBox(height: 12),
                      Text(
                        quotes[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: onFav,
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.redAccent : null),
              ),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                  onPressed: onCopy, icon: const Icon(Icons.copy)),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                  onPressed: onShare, icon: const Icon(Icons.share)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onNew,
              icon: const Icon(Icons.refresh),
              label: const Text('Naya Quote'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavPage extends StatelessWidget {
  final List<int> favs;
  final void Function(int) onRemove;
  final void Function(int) onShare;
  const _FavPage(
      {required this.favs, required this.onRemove, required this.onShare});

  @override
  Widget build(BuildContext context) {
    if (favs.isEmpty) {
      return const Center(
        child: Text('Abhi koi favorite nahi hai.\nQuote pe heart dabao.',
            textAlign: TextAlign.center),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favs.length,
      itemBuilder: (_, i) {
        final q = favs[i];
        return Card(
          child: ListTile(
            title: Text(quotes[q]),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                    icon: const Icon(Icons.share), onPressed: () => onShare(q)),
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                  onPressed: () => onRemove(q),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
