import 'dart:math';

/// Service to generate random "wacky" names
class NameGeneratorService {
  static final List<String> _adjectives = [
    'Happy',
    'Zany',
    'Purple',
    'Dancing',
    'Singing',
    'Jumping',
    'Sleepy',
    'Hungry',
    'Silly',
    'Brave',
    'Clever',
    'Swift',
    'Bright',
    'Fuzzy',
    'Wobbly',
    'Giggly',
    'Lucky',
    'Shiny',
    'Noisy',
    'Quiet',
    'Grumpy',
    'Polite',
    'Clumsy',
    'Fancy',
    'Spicy',
    'Cool',
    'Wild',
    'Calm',
    'Eager',
    'Proud',
  ];

  static final List<String> _animals = [
    'Giraffe',
    'Badger',
    'Toaster', // Not an animal, but wacky!
    'Penguin',
    'Lion',
    'Tiger',
    'Bear',
    'Zebra',
    'Monkey',
    'Elephant',
    'Kangaroo',
    'Koala',
    'Panda',
    'Sloth',
    'Otter',
    'Fox',
    'Owl',
    'Rabbit',
    'Turtle',
    'Dolphin',
    'Whale',
    'Shark',
    'Octopus',
    'Squid',
    'Crab',
    'Lobster',
    'Starfish',
    'Jellyfish',
    'Seahorse',
    'Unicorn',
    'Dragon',
    'Robot',
    'Alien',
    'Ninja',
    'Pirate',
    'Wizard',
  ];

  /// Generate a random wacky name
  static String generate() {
    final random = Random();
    final adjective = _adjectives[random.nextInt(_adjectives.length)];
    final animal = _animals[random.nextInt(_animals.length)];
    return '$adjective $animal';
  }
}
