import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/foundation.dart';

class ReceiptScanningService {
  static final TextRecognizer _textRecognizer = TextRecognizer();
  
  // Common plant names that might appear on receipts
  static const List<String> _commonPlantNames = [
    'rose', 'roses',
    'snake plant', 'sansevieria',
    'pothos', 'golden pothos',
    'fiddle leaf fig', 'ficus lyrata',
    'monstera', 'monstera deliciosa',
    'peace lily', 'spathiphyllum',
    'rubber plant', 'ficus elastica',
    'spider plant', 'chlorophytum',
    'zz plant', 'zamioculcas',
    'basil', 'sweet basil',
    'lavender', 'lavandula',
    'tomato', 'tomatoes', 'cherry tomato',
    'succulent', 'succulents',
    'cactus', 'cacti',
    'aloe', 'aloe vera',
    'philodendron',
    'dracaena',
    'fern', 'boston fern',
    'orchid', 'orchids',
    'geranium', 'geraniums',
    'petunia', 'petunias',
    'marigold', 'marigolds',
    'sunflower', 'sunflowers',
    'zinnia', 'zinnias',
    'impatiens',
    'begonia', 'begonias',
    'jade plant', 'crassula',
    'string of pearls',
    'bird of paradise',
    'calathea',
    'croton',
    'dieffenbachia',
    'english ivy',
    'fittonia',
    'hoya',
    'maranta',
    'Norfolk pine',
    'parlor palm',
    'ponytail palm',
    'prayer plant',
    'schefflera',
    'tradescantia',
    'yucca',
    'anthurium',
    'bromeliad',
    'cyclamen',
    'gardenia',
    'hibiscus',
    'jasmine',
    'lily', 'lilies',
    'peony', 'peonies',
    'tulip', 'tulips',
    'daffodil', 'daffodils',
    'hyacinth', 'hyacinths',
    'crocus',
    'iris',
    'dahlia', 'dahlias',
    'chrysanthemum', 'mums',
    'aster', 'asters',
    'cosmos',
    'salvia',
    'verbena',
    'vinca',
    'coleus',
    'caladium',
    'elephant ear',
    'hostas',
    'astilbe',
    'bleeding heart',
    'coral bells',
    'heuchera',
    'japanese maple',
    'boxwood',
    'azalea', 'azaleas',
    'rhododendron',
    'hydrangea', 'hydrangeas',
    'mint', 'peppermint', 'spearmint',
    'rosemary',
    'thyme',
    'oregano',
    'parsley',
    'cilantro',
    'chives',
    'sage',
    'dill',
    'fennel',
    'lettuce',
    'spinach',
    'kale',
    'arugula',
    'radish', 'radishes',
    'carrot', 'carrots',
    'pepper', 'peppers', 'bell pepper',
    'cucumber', 'cucumbers',
    'zucchini',
    'squash',
    'pumpkin', 'pumpkins',
    'eggplant',
    'okra',
    'bean', 'beans',
    'pea', 'peas',
    'corn',
    'strawberry', 'strawberries',
    'blueberry', 'blueberries',
    'raspberry', 'raspberries',
    'blackberry', 'blackberries',
    'grape', 'grapes',
    'apple tree',
    'citrus', 'lemon', 'lime', 'orange',
  ];

  // Keywords that often appear with plant names on receipts
  static const List<String> _plantKeywords = [
    'plant', 'plants',
    'flower', 'flowers',
    'tree', 'trees',
    'shrub', 'shrubs',
    'bush', 'bushes',
    'herb', 'herbs',
    'vegetable', 'vegetables',
    'fruit', 'fruits',
    'seed', 'seeds',
    'seedling', 'seedlings',
    'pot', 'potted',
    'hanging',
    'indoor',
    'outdoor',
    'annual',
    'perennial',
    'bulb', 'bulbs',
    'cutting', 'cuttings',
    'starter',
    'young',
    'mature',
    'flowering',
    'blooming',
    'foliage',
    'tropical',
    'exotic',
    'native',
    'organic',
    'heirloom',
    'hybrid',
  ];

  static Future<List<String>> scanReceiptForPlants(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      List<String> foundPlants = [];
      String fullText = recognizedText.text.toLowerCase();
      
      if (kDebugMode) {
        print('Receipt OCR Text: $fullText');
      }
      
      // Look for plant names in the extracted text
      for (String plantName in _commonPlantNames) {
        if (fullText.contains(plantName.toLowerCase())) {
          // Check if this plant name appears in a context that suggests it's actually a plant
          if (_isLikelyPlantPurchase(fullText, plantName)) {
            // Capitalize the first letter of each word for display
            String displayName = _capitalizeWords(plantName);
            if (!foundPlants.contains(displayName)) {
              foundPlants.add(displayName);
            }
          }
        }
      }
      
      // Also look for lines that contain plant keywords
      List<String> lines = recognizedText.text.split('\n');
      for (String line in lines) {
        String lowerLine = line.toLowerCase();
        if (_containsPlantKeyword(lowerLine) && _looksLikePlantItem(lowerLine)) {
          // Extract potential plant names from this line
          List<String> potentialPlants = _extractPlantNamesFromLine(line);
          for (String plant in potentialPlants) {
            String displayName = _capitalizeWords(plant);
            if (!foundPlants.contains(displayName) && plant.length > 2) {
              foundPlants.add(displayName);
            }
          }
        }
      }
      
      if (kDebugMode) {
        print('Found plants: $foundPlants');
      }
      
      return foundPlants;
    } catch (e) {
      if (kDebugMode) {
        print('Error scanning receipt: $e');
      }
      return [];
    }
  }
  
  static bool _isLikelyPlantPurchase(String fullText, String plantName) {
    // Look for the plant name near plant-related keywords or pricing
    List<String> words = fullText.split(RegExp(r'\s+'));
    int plantIndex = -1;
    
    for (int i = 0; i < words.length; i++) {
      if (words[i].contains(plantName.toLowerCase())) {
        plantIndex = i;
        break;
      }
    }
    
    if (plantIndex == -1) return false;
    
    // Check words around the plant name for context
    int contextRange = 5;
    int start = (plantIndex - contextRange).clamp(0, words.length);
    int end = (plantIndex + contextRange + 1).clamp(0, words.length);
    
    List<String> contextWords = words.sublist(start, end);
    String context = contextWords.join(' ');
    
    // Look for plant keywords or price indicators in context
    bool hasPlantContext = _plantKeywords.any((keyword) => 
        context.contains(keyword.toLowerCase()));
    
    bool hasPriceContext = RegExp(r'\$\d+|\d+\.\d{2}').hasMatch(context);
    
    return hasPlantContext || hasPriceContext;
  }
  
  static bool _containsPlantKeyword(String line) {
    return _plantKeywords.any((keyword) => 
        line.contains(keyword.toLowerCase()));
  }
  
  static bool _looksLikePlantItem(String line) {
    // Check if line looks like a receipt item (has price, quantity, etc.)
    return RegExp(r'\$\d+|\d+\.\d{2}|\bqty\b|\bx\d+\b|\d+\s*@').hasMatch(line.toLowerCase());
  }
  
  static List<String> _extractPlantNamesFromLine(String line) {
    List<String> plants = [];
    
    // Remove common receipt elements (prices, quantities, etc.)
    String cleanLine = line.replaceAll(RegExp(r'\$\d+\.?\d*'), '');
    cleanLine = cleanLine.replaceAll(RegExp(r'\bqty\s*\d+\b'), '');
    cleanLine = cleanLine.replaceAll(RegExp(r'\d+\s*@\s*\$?\d+\.?\d*'), '');
    cleanLine = cleanLine.replaceAll(RegExp(r'\bx\d+\b'), '');
    cleanLine = cleanLine.replaceAll(RegExp(r'\b\d+\s*for\s*\$?\d+\.?\d*\b'), '');
    
    // Look for plant names in the cleaned line
    for (String plantName in _commonPlantNames) {
      if (cleanLine.toLowerCase().contains(plantName.toLowerCase())) {
        plants.add(plantName);
      }
    }
    
    // If no specific plant names found, try to extract the main item name
    if (plants.isEmpty) {
      // Remove plant keywords and see what's left
      String itemName = cleanLine;
      for (String keyword in _plantKeywords) {
        itemName = itemName.replaceAll(RegExp(keyword, caseSensitive: false), '');
      }
      
      itemName = itemName.trim();
      if (itemName.isNotEmpty && itemName.length > 2) {
        // Split by common separators and take the longest meaningful part
        List<String> parts = itemName.split(RegExp(r'[,-/()]'));
        for (String part in parts) {
          part = part.trim();
          if (part.length > 3 && !RegExp(r'^\d+\.?\d*$').hasMatch(part)) {
            plants.add(part);
            break; // Take the first meaningful part
          }
        }
      }
    }
    
    return plants;
  }
  
  static String _capitalizeWords(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
  
  static void dispose() {
    _textRecognizer.close();
  }
}