class Recipe {
  final String id;
  final String name;
  final String description;
  final String category;
  final int prepTime;
  final int cookTime;
  final int servings;
  final double carbonFootprint;
  final List<String> ingredients;
  final List<String> instructions;
  final String imageUrl;
  final List<String> tags;
  final bool isVegetarian;
  final bool isVegan;
  final bool isGlutenFree;
  final String difficulty;

  Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.carbonFootprint,
    required this.ingredients,
    required this.instructions,
    required this.imageUrl,
    required this.tags,
    this.isVegetarian = false,
    this.isVegan = false,
    this.isGlutenFree = false,
    required this.difficulty,
  });

  int get totalTime => prepTime + cookTime;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'carbonFootprint': carbonFootprint,
      'ingredients': ingredients,
      'instructions': instructions,
      'imageUrl': imageUrl,
      'tags': tags,
      'isVegetarian': isVegetarian,
      'isVegan': isVegan,
      'isGlutenFree': isGlutenFree,
      'difficulty': difficulty,
    };
  }

  factory Recipe.fromMap(Map<String, dynamic> map) {
    return Recipe(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      prepTime: map['prepTime'] ?? 0,
      cookTime: map['cookTime'] ?? 0,
      servings: map['servings'] ?? 0,
      carbonFootprint: (map['carbonFootprint'] ?? 0).toDouble(),
      ingredients: List<String>.from(map['ingredients'] ?? []),
      instructions: List<String>.from(map['instructions'] ?? []),
      imageUrl: map['imageUrl'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      isVegetarian: map['isVegetarian'] ?? false,
      isVegan: map['isVegan'] ?? false,
      isGlutenFree: map['isGlutenFree'] ?? false,
      difficulty: map['difficulty'] ?? 'Medium',
    );
  }
}

// Sample Recipes
class SampleRecipes {
  static List<Recipe> get recipes => [
    Recipe(
      id: '1',
      name: 'Quinoa Buddha Bowl',
      description: 'Nutritious plant-based bowl with quinoa and vegetables',
      category: 'Main Course',
      prepTime: 15,
      cookTime: 20,
      servings: 2,
      carbonFootprint: 0.8,
      ingredients: [
        '1 cup quinoa',
        '2 cups mixed vegetables',
        '1 avocado',
        '2 tbsp tahini',
        '1 lemon',
        'Salt and pepper to taste',
      ],
      instructions: [
        'Cook quinoa according to package instructions',
        'Roast vegetables at 400°F for 20 minutes',
        'Prepare tahini dressing with lemon juice',
        'Assemble bowl with quinoa, vegetables, and avocado',
        'Drizzle with dressing and serve',
      ],
      imageUrl: 'https://via.placeholder.com/400x300/2ECC71/FFFFFF?text=Buddha+Bowl',
      tags: ['Vegan', 'Gluten-Free', 'High-Protein'],
      isVegetarian: true,
      isVegan: true,
      isGlutenFree: true,
      difficulty: 'Easy',
    ),
    Recipe(
      id: '2',
      name: 'Lentil Curry',
      description: 'Spicy and flavorful red lentil curry',
      category: 'Main Course',
      prepTime: 10,
      cookTime: 25,
      servings: 4,
      carbonFootprint: 0.6,
      ingredients: [
        '1 cup red lentils',
        '1 onion, diced',
        '2 cloves garlic',
        '1 tbsp curry powder',
        '1 can coconut milk',
        '2 cups vegetable broth',
        'Fresh cilantro',
      ],
      instructions: [
        'Sauté onion and garlic until soft',
        'Add curry powder and cook for 1 minute',
        'Add lentils, coconut milk, and broth',
        'Simmer for 20 minutes until lentils are tender',
        'Garnish with cilantro and serve with rice',
      ],
      imageUrl: 'https://via.placeholder.com/400x300/F39C12/FFFFFF?text=Lentil+Curry',
      tags: ['Vegan', 'Gluten-Free', 'One-Pot'],
      isVegetarian: true,
      isVegan: true,
      isGlutenFree: true,
      difficulty: 'Easy',
    ),
    Recipe(
      id: '3',
      name: 'Chickpea Salad Sandwich',
      description: 'Protein-packed vegan sandwich filling',
      category: 'Lunch',
      prepTime: 10,
      cookTime: 0,
      servings: 2,
      carbonFootprint: 0.4,
      ingredients: [
        '1 can chickpeas, drained',
        '2 tbsp vegan mayo',
        '1 celery stalk, diced',
        '1 tbsp mustard',
        'Salt and pepper',
        'Whole grain bread',
        'Lettuce and tomato',
      ],
      instructions: [
        'Mash chickpeas with a fork',
        'Mix in mayo, celery, mustard, salt, and pepper',
        'Toast bread if desired',
        'Assemble sandwich with lettuce and tomato',
        'Serve immediately',
      ],
      imageUrl: 'https://via.placeholder.com/400x300/3498DB/FFFFFF?text=Chickpea+Sandwich',
      tags: ['Vegan', 'Quick', 'No-Cook'],
      isVegetarian: true,
      isVegan: true,
      difficulty: 'Easy',
    ),
    Recipe(
      id: '4',
      name: 'Vegetable Stir Fry',
      description: 'Quick and colorful veggie stir fry',
      category: 'Main Course',
      prepTime: 15,
      cookTime: 10,
      servings: 3,
      carbonFootprint: 0.5,
      ingredients: [
        '3 cups mixed vegetables',
        '2 tbsp soy sauce',
        '1 tbsp sesame oil',
        '2 cloves garlic',
        '1 inch ginger',
        'Rice or noodles',
      ],
      instructions: [
        'Heat sesame oil in a wok',
        'Add garlic and ginger, cook for 30 seconds',
        'Add vegetables and stir fry for 5-7 minutes',
        'Add soy sauce and toss well',
        'Serve over rice or noodles',
      ],
      imageUrl: 'https://via.placeholder.com/400x300/27AE60/FFFFFF?text=Veggie+Stir+Fry',
      tags: ['Vegan', 'Quick', 'Asian'],
      isVegetarian: true,
      isVegan: true,
      difficulty: 'Easy',
    ),
    Recipe(
      id: '5',
      name: 'Overnight Oats',
      description: 'Easy no-cook breakfast packed with nutrients',
      category: 'Breakfast',
      prepTime: 5,
      cookTime: 0,
      servings: 1,
      carbonFootprint: 0.3,
      ingredients: [
        '1/2 cup rolled oats',
        '1/2 cup plant milk',
        '1 tbsp chia seeds',
        '1 tbsp maple syrup',
        'Fresh berries',
        'Nuts and seeds',
      ],
      instructions: [
        'Mix oats, milk, chia seeds, and maple syrup in a jar',
        'Refrigerate overnight',
        'Top with fresh berries and nuts before serving',
        'Enjoy cold or heat if desired',
      ],
      imageUrl: 'https://via.placeholder.com/400x300/9B59B6/FFFFFF?text=Overnight+Oats',
      tags: ['Vegan', 'No-Cook', 'Meal-Prep'],
      isVegetarian: true,
      isVegan: true,
      isGlutenFree: true,
      difficulty: 'Easy',
    ),
    Recipe(
      id: '6',
      name: 'Sweet Potato Black Bean Tacos',
      description: 'Delicious plant-based tacos',
      category: 'Main Course',
      prepTime: 15,
      cookTime: 25,
      servings: 4,
      carbonFootprint: 0.7,
      ingredients: [
        '2 sweet potatoes, cubed',
        '1 can black beans',
        'Taco seasoning',
        'Corn tortillas',
        'Avocado',
        'Salsa',
        'Cilantro',
      ],
      instructions: [
        'Roast sweet potato cubes at 425°F for 25 minutes',
        'Heat black beans with taco seasoning',
        'Warm tortillas',
        'Fill tortillas with sweet potato and beans',
        'Top with avocado, salsa, and cilantro',
      ],
      imageUrl: 'https://via.placeholder.com/400x300/E74C3C/FFFFFF?text=Sweet+Potato+Tacos',
      tags: ['Vegan', 'Mexican', 'Gluten-Free'],
      isVegetarian: true,
      isVegan: true,
      isGlutenFree: true,
      difficulty: 'Medium',
    ),
  ];
}