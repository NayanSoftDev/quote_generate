import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote_model.dart';
import '../../core/constants/app_constants.dart';

class QuoteRepository {
  final http.Client client;

  QuoteRepository({required this.client});

  Future<QuoteModel> getRandomQuote() async {
    try {
      print('🔍 Fetching random quote from API...');

      final response = await client.get(
        Uri.parse('${AppConstants.baseUrl}/random'),
      ).timeout(const Duration(seconds: 10));

      print('📡 API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print('✅ Quote fetched successfully: ${jsonData['content']}');
        return QuoteModel.fromJson(jsonData);
      } else {
        print('❌ API Error: ${response.statusCode}');
        throw Exception('Failed to load quote: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching quote: $e');
      // Return a default quote in case of error
      return _getDefaultQuote();
    }
  }

  QuoteModel _getDefaultQuote() {
    // List of default quotes to use when API fails
    final defaultQuotes = [
      QuoteModel(
        id: '1',
        content: 'The only way to do great work is to love what you do.',
        author: 'Steve Jobs',
        tags: ['inspiration'],
      ),
      QuoteModel(
        id: '2',
        content: 'Innovation distinguishes between a leader and a follower.',
        author: 'Steve Jobs',
        tags: ['business'],
      ),
      QuoteModel(
        id: '3',
        content: 'Your time is limited, so don\'t waste it living someone else\'s life.',
        author: 'Steve Jobs',
        tags: ['life'],
      ),
    ];

    // Return a random default quote
    final randomIndex = DateTime.now().millisecond % defaultQuotes.length;
    return defaultQuotes[randomIndex];
  }
}