import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/quote_card.dart';

const _quotes = [
  _QuoteData(
    text:
        'Do not save what is left after spending, but spend what is left after saving.',
    author: 'Warren Buffett',
    category: 'Savings',
  ),
  _QuoteData(
    text:
        'Financial freedom is available to those who learn about it and work for it.',
    author: 'Robert Kiyosaki',
    category: 'Freedom',
  ),
  _QuoteData(
    text:
        'A budget is telling your money where to go instead of wondering where it went.',
    author: 'Dave Ramsey',
    category: 'Budgeting',
  ),
  _QuoteData(
    text: 'An investment in knowledge pays the best interest.',
    author: 'Benjamin Franklin',
    category: 'Investing',
  ),
  _QuoteData(
    text:
        'You must gain control over your money or the lack of it will forever control you.',
    author: 'Dave Ramsey',
    category: 'Control',
  ),
  _QuoteData(
    text:
        'It\'s not how much money you make, but how much money you keep, how hard it works for you, and how many generations you keep it for.',
    author: 'Robert Kiyosaki',
    category: 'Wealth',
  ),
  _QuoteData(
    text: 'The goal isn\'t more money. The goal is living life on your terms.',
    author: 'Chris Brogan',
    category: 'Mindset',
  ),
  _QuoteData(
    text: 'Save money and money will save you.',
    author: 'Jamaican Proverb',
    category: 'Savings',
  ),
  _QuoteData(
    text: 'Beware of small expenses; a small leak will sink a great ship.',
    author: 'Benjamin Franklin',
    category: 'Expenses',
  ),
  _QuoteData(
    text:
        'Rich people have small TVs and big libraries. Poor people have big TVs and small libraries.',
    author: 'Zig Ziglar',
    category: 'Mindset',
  ),
  _QuoteData(
    text: 'Never spend your money before you have it.',
    author: 'Thomas Jefferson',
    category: 'Discipline',
  ),
  _QuoteData(
    text: 'Every time you borrow money, you\'re robbing your future self.',
    author: 'Nathan W. Morris',
    category: 'Debt',
  ),
  _QuoteData(
    text:
        'Stop buying things you don\'t need to impress people you don\'t like with money you don\'t have.',
    author: 'Will Rogers',
    category: 'Mindset',
  ),
  _QuoteData(
    text:
        'Financial planning is like navigation: if you know where you are and where you want to go, navigation isn\'t too difficult.',
    author: 'Idowu Koyenikan',
    category: 'Planning',
  ),
  _QuoteData(
    text:
        'Investing in yourself is the best investment you will ever make. It will not only improve your life, it will improve the lives of all those around you.',
    author: 'Robin Sharma',
    category: 'Growth',
  ),
  _QuoteData(
    text:
        'The stock market is a device for transferring money from the impatient to the patient.',
    author: 'Warren Buffett',
    category: 'Investing',
  ),
  _QuoteData(
    text:
        'A woman who knows her worth does not need to lower her standards — she raises the bar.',
    author: 'African Wisdom',
    category: 'Empowerment',
  ),
  _QuoteData(
    text:
        'She believed she could build wealth, so she tracked every shilling, saved every month, and she did.',
    author: 'MelaFi',
    category: 'Empowerment',
  ),
  _QuoteData(
    text:
        'Your financial future is created by the decisions you make today. Make them count.',
    author: 'MelaFi',
    category: 'Motivation',
  ),
  _QuoteData(
    text:
        'Wealth is not about having a lot of money; it\'s about having a lot of options.',
    author: 'Chris Rock',
    category: 'Freedom',
  ),
];

class _QuoteData {
  final String text;
  final String author;
  final String category;
  const _QuoteData(
      {required this.text, required this.author, required this.category});
}

class MotivationScreen extends StatefulWidget {
  const MotivationScreen({super.key});

  @override
  State<MotivationScreen> createState() => _MotivationScreenState();
}

class _MotivationScreenState extends State<MotivationScreen> {
  late int _weekIndex;
  late PageController _ctrl;

  @override
  void initState() {
    super.initState();
    _weekIndex =
        DateTime.now().difference(DateTime(DateTime.now().year)).inDays ~/
            7 %
            _quotes.length;
    _ctrl = PageController(initialPage: _weekIndex);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _share(String text, String author) {
    Clipboard.setData(ClipboardData(text: '"$text" — $author'));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Quote copied to clipboard!',
            style: GoogleFonts.poppins(color: AppColors.white)),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        title: const Text('Weekly Inspiration'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This Week\'s Quote',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Swipe to explore all 20 quotes',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.whiteOpacity60),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              itemCount: _quotes.length,
              onPageChanged: (i) => setState(() => _weekIndex = i),
              itemBuilder: (_, i) {
                final q = _quotes[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  child: QuoteCard(
                    quote: q.text,
                    author: q.author,
                    onShare: () => _share(q.text, q.author),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: _PageIndicator(
                count: _quotes.length, current: _weekIndex),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: _CategoryTag(
                category: _quotes[_weekIndex].category),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int count;
  final int current;
  const _PageIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(count, (i) {
          final active = i == current;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: active ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: active ? AppColors.gold : AppColors.whiteOpacity40,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
      ),
    );
  }
}

class _CategoryTag extends StatelessWidget {
  final String category;
  const _CategoryTag({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Text(
        '# $category',
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: AppColors.gold,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
