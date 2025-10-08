import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../controllers/quote_controller.dart';
import '../../data/repositories/quote_repository.dart';
import '../../core/constants/app_constants.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final QuoteController quoteController;

  @override
  void initState() {
    super.initState();
    // Initialize dependencies
    final client = http.Client();
    final quoteRepository = QuoteRepository(client: client);
    quoteController = QuoteController(quoteRepository: quoteRepository);

    print('🚀 HomePage initialized');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          AppConstants.appName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      body: Container(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            // Header
            _buildHeader(),
            const SizedBox(height: AppConstants.paddingLarge),

            // Quote Card
            Expanded(
              child: _buildQuoteSection(),
            ),

            // Button Section
            _buildButtonSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
      child: const Column(
        children: [
          Icon(
            Icons.format_quote_rounded,
            size: 40,
            color: Colors.blue,
          ),
          SizedBox(height: AppConstants.paddingSmall),
          Text(
            'Daily Inspiration',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteSection() {
    return Obx(() {
      // Show loading state
      if (quoteController.isLoading.value) {
        return _buildLoadingState();
      }

      // Show error state (only if we don't have any quote to show)
      if (quoteController.hasError && !quoteController.hasQuote) {
        return _buildErrorState();
      }

      // Show quote
      return _buildQuoteCard();
    });
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            strokeWidth: 3,
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Text(
            'Fetching inspirational quote...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: Colors.red[300],
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          Text(
            quoteController.error.value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: AppConstants.paddingLarge),
          _buildRetryButton(),
        ],
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      shadowColor: Colors.blue.withOpacity(0.2),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.blue.shade50],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Quote icon
            Icon(
              Icons.format_quote_rounded,
              size: 32,
              color: Colors.blue.withOpacity(0.7),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Quote text
            Text(
              quoteController.currentQuote.value.content,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppConstants.paddingLarge),

            // Author section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 16,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    quoteController.currentQuote.value.author,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonSection() {
    return Column(
      children: [
        const SizedBox(height: AppConstants.paddingMedium),
        _buildNewQuoteButton(),
        const SizedBox(height: AppConstants.paddingSmall),
        _buildRetryButton(),
      ],
    );
  }

  Widget _buildNewQuoteButton() {
    return SizedBox(
      width: double.infinity,
      height: AppConstants.buttonHeight,
      child: Obx(() {
        return ElevatedButton(
          onPressed: quoteController.isLoading.value ? null : () {
            print('🎯 New Quote button pressed');
            quoteController.getNewQuote();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: quoteController.isLoading.value
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.autorenew_rounded, size: 20),
              SizedBox(width: AppConstants.paddingSmall),
              Text(
                'New Quote',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: TextButton(
        onPressed: () {
          print('🔄 Retry button pressed');
          quoteController.fetchRandomQuote();
        },
        style: TextButton.styleFrom(
          foregroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Retry',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    quoteController.dispose();
    super.dispose();
  }
}