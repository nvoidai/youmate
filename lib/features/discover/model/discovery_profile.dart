import 'package:equatable/equatable.dart';

class DiscoveryProfile extends Equatable {
  const DiscoveryProfile({
    required this.name, required this.age, required this.initial, required this.bio,
    required this.interests, required this.distance, required this.firstDateIdea,
  });
  final String name;
  final int age;
  final String initial;
  final String bio;
  final List<String> interests;
  final String distance;
  final String firstDateIdea;

  static const samples = <DiscoveryProfile>[
    DiscoveryProfile(name: 'Aanya', age: 26, initial: 'A', bio: 'Coffee person, open-mic regular, always up for a new café.', interests: ['Coffee', 'Books', 'Open mics'], distance: 'Within 5 km', firstDateIdea: 'Brew Lane Café · 1.2 km from you both'),
    DiscoveryProfile(name: 'Riya', age: 25, initial: 'R', bio: 'Weekend explorer, loves food walks and live music.', interests: ['Food walks', 'Music', 'Travel'], distance: 'Within 3 km', firstDateIdea: 'Page & Pour · 2.0 km from you both'),
    DiscoveryProfile(name: 'Meera', age: 27, initial: 'M', bio: 'A good book, a long walk and an excellent cup of chai.', interests: ['Books', 'Outdoors', 'Chai'], distance: 'Within 7 km', firstDateIdea: 'Green Cup · 1.8 km from you both'),
  ];

  @override
  List<Object?> get props => [name, age, initial, bio, interests, distance, firstDateIdea];
}
