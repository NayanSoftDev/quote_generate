import 'package:get/get.dart';
import '../../data/models/quote_model.dart';
import '../../data/repositories/quote_repository.dart';

class QuoteController extends GetxController {
  final QuoteRepository _quoteRepository;

  final Rx<QuoteModel> currentQuote = QuoteModel(
    id: 'initial',
    content: 'Tap the button to get a random quote!',
    author: 'Quote Generator',
    tags: [],
  ).obs;

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  QuoteController({required QuoteRepository quoteRepository})
      : _quoteRepository = quoteRepository;

  Future<void> fetchRandomQuote() async {
    try {
      isLoading.value = true;
      error.value = '';
      print('🔄 Fetching new quote...');

      final quote = await _quoteRepository.getRandomQuote();
      currentQuote.value = quote;

      print('🎉 Quote updated: ${quote.content}');

    } catch (e) {
      error.value = 'Failed to load quote: $e';
      print('❌ Controller Error: $e');

      // Show error snackbar
      Get.snackbar(
        'Error',
        error.value,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
      print('🏁 Loading completed');
    }
  }

  void getNewQuote() {
    print('🔄 New Quote button pressed');
    fetchRandomQuote();
  }

  bool get hasError => error.value.isNotEmpty;
  bool get hasQuote => currentQuote.value.content.isNotEmpty;
}