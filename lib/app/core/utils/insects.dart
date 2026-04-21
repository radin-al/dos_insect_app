class DOSInsects {
  static final Map<String, Map<String, dynamic>> insects = {
    'millipede': {
      'imagePath': 'assets/insects/millipede.jpg',
      'insectName': 'Millipede',
      'specificName': 'Millipedes',
      'localName': 'Aligat',
      'description': 'Long, segmented body with two pairs of legs per segment.',
      'color': 'Black with yellow bands.',
      'behavior':
          'Slow-moving, non-venomous creatures that curl up into a tight coil when disturbed.',
      'habitat':
          'Commonly found in damp, dark places like under rocks, logs, and leaf litter.',
      'specificLocation':
          'Mindanao State University Dalican D.O.S Maguindanao Del Norte',
    },
    'mosquito_culicidae': {
      'imagePath': 'assets/insects/mosquito_culicidae.jpg',
      'insectName': 'Mosquito',
      'specificName': 'Culicidae',
      'localName': 'Lamok',
      'description':
          'Small flying insects with long legs and a proboscis for feeding on blood.',
      'color': 'Gray or black with white markings.',
      'behavior':
          'Active during dawn and dusk; females feed on blood to lay eggs.',
      'habitat':
          'Found near stagnant water sources like ponds, puddles, and containers.',
      'specificLocation':
          'Residential areas and near water bodies in Datu Odin Sinsuat.',
    },
    'housefly_musca_domestica': {
      'imagePath': 'assets/insects/house_fly_musca_domestica.jpg',
      'insectName': 'Housefly',
      'specificName': 'Musca domestica',
      'localName': 'Langaw',
      'description': 'Small flying insect with a gray body and red eyes.',
      'color': 'Gray with black stripes.',
      'behavior': 'Feeds on decaying organic matter and spreads diseases.',
      'habitat':
          'Common in human settlements, especially near garbage and food.',
      'specificLocation': 'Urban and rural areas in Datu Odin Sinsuat.',
    },
    'ants_formicidae': {
      'imagePath': 'assets/insects/ant_formicidae.jpeg',
      'insectName': 'Ant',
      'specificName': 'Formicidae',
      'localName': 'Langgam',
      'description': 'Small social insects that live in colonies.',
      'color': 'Black, brown, or red.',
      'behavior':
          'Highly organized; forage for food and defend their colonies.',
      'habitat': 'Found in soil, under rocks, and in trees.',
      'specificLocation': 'Common in gardens and forests in Datu Odin Sinsuat.',
    },
    'cockroaches_blattodea': {
      'imagePath': 'assets/insects/cockroaches_blattodea.jpeg',
      'insectName': 'Cockroach',
      'specificName': 'Blattodea',
      'localName': 'Ipis',
      'description':
          'Flat-bodied insects with long antennae and rapid movements.',
      'color': 'Brown or black.',
      'behavior': 'Nocturnal; scavenges for food in dark, damp areas.',
      'habitat': 'Found in kitchens, bathrooms, and sewers.',
      'specificLocation': 'Urban areas in Datu Odin Sinsuat.',
    },
    'butterflies_lepidoptera': {
      'imagePath': 'assets/insects/butterflies_lepidoptera.jpg',
      'insectName': 'Butterfly',
      'specificName': 'Lepidoptera',
      'localName': 'Paruparo',
      'description':
          'Colorful flying insects with large wings and a proboscis for feeding on nectar.',
      'color': 'Varies widely; often bright and patterned.',
      'behavior': 'Active during the day; pollinates flowers.',
      'habitat': 'Found in gardens, forests, and meadows.',
      'specificLocation':
          'Mindanao State University Dalican campus and nearby forests.',
    },
    'moths_lepidoptera': {
      'imagePath': 'assets/insects/moths_lepidoptera.jpg',
      'insectName': 'Moth',
      'specificName': 'Lepidoptera',
      'localName': 'Gamu-gamo',
      'description': 'Nocturnal flying insects with feathery antennae.',
      'color': 'Usually dull brown or gray.',
      'behavior': 'Attracted to light; feeds on nectar and other liquids.',
      'habitat': 'Found in forests, gardens, and near light sources.',
      'specificLocation':
          'Residential and forested areas in Datu Odin Sinsuat.',
    },
    'beetles_coleoptera': {
      'imagePath': 'assets/insects/beetles_coleoptera.jpeg',
      'insectName': 'Beetle',
      'specificName': 'Coleoptera',
      'localName': 'Salagubang',
      'description': 'Hard-shelled insects with chewing mouthparts.',
      'color': 'Varies; often black, brown, or metallic.',
      'behavior': 'Feeds on plants, wood, and decaying matter.',
      'habitat': 'Found in soil, under bark, and in leaf litter.',
      'specificLocation':
          'Forests and agricultural areas in Datu Odin Sinsuat.',
    },
    'damselflies_odonata': {
      'imagePath': 'assets/insects/damselflies_odonata.jpg',
      'insectName': 'Damselfly',
      'specificName': 'Odonata',
      'localName': 'Tutubi',
      'description':
          'Slender flying insects with long bodies and wings held together when at rest.',
      'color': 'Bright blue, green, or red.',
      'behavior': 'Predatory; feeds on small insects near water.',
      'habitat': 'Found near freshwater sources like ponds and streams.',
      'specificLocation': 'Near rivers and streams in Datu Odin Sinsuat.',
    },
    'grasshoppers_caelifera': {
      'imagePath': 'assets/insects/grasshoppers_caelifera.jpg',
      'insectName': 'Grasshopper',
      'specificName': 'Caelifera',
      'localName': 'Balang',
      'description': 'Herbivorous insects with powerful hind legs for jumping.',
      'color': 'Green, brown, or yellow.',
      'behavior': 'Active during the day; feeds on plants.',
      'habitat': 'Found in grasslands and agricultural fields.',
      'specificLocation': 'Grassy areas and farms in Datu Odin Sinsuat.',
    },
    'crickets_gryllidae': {
      'imagePath': 'assets/insects/crickets_gryllidae.jpg',
      'insectName': 'Cricket',
      'specificName': 'Gryllidae',
      'localName': 'Kuliglig',
      'description': 'Nocturnal insects known for their chirping sounds.',
      'color': 'Brown or black.',
      'behavior':
          'Feeds on plants and small insects; males chirp to attract females.',
      'habitat': 'Found in soil, under rocks, and in grassy areas.',
      'specificLocation': 'Gardens and fields in Datu Odin Sinsuat.',
    },
    'praying_mantises': {
      'imagePath': 'assets/insects/praying_mantises.jpg',
      'insectName': 'Praying Mantis',
      'specificName': 'Mantodea',
      'localName': 'Sambalilo',
      'description':
          'Predatory insects with elongated bodies and forelegs adapted for catching prey.',
      'color': 'Green or brown.',
      'behavior': 'Ambush predators; feed on other insects.',
      'habitat': 'Found in gardens, forests, and grasslands.',
      'specificLocation': 'Forests and gardens in Datu Odin Sinsuat.',
    },
    'cicadas_cicadidae': {
      'imagePath': 'assets/insects/cicadas_cicadidae.jpg',
      'insectName': 'Cicada',
      'specificName': 'Cicadidae',
      'localName': 'Kuliglig',
      'description': 'Large insects known for their loud, rhythmic calls.',
      'color': 'Green, brown, or black.',
      'behavior':
          'Feeds on plant sap; males produce loud calls to attract females.',
      'habitat': 'Found in trees and shrubs.',
      'specificLocation': 'Forests and gardens in Datu Odin Sinsuat.',
    },
    'stink_bugs_pentatomidae': {
      'imagePath': 'assets/insects/stink_bugs_pentatomidae.jpg',
      'insectName': 'Stink Bug',
      'specificName': 'Pentatomidae',
      'localName': 'Bangang',
      'description':
          'Shield-shaped insects that emit a foul odor when threatened.',
      'color': 'Green or brown.',
      'behavior':
          'Feeds on plants; releases a foul-smelling liquid as a defense mechanism.',
      'habitat': 'Found in gardens and agricultural fields.',
      'specificLocation': 'Farms and gardens in Datu Odin Sinsuat.',
    },
    'fireflies_lampyridae': {
      'imagePath': 'assets/insects/fireflies_lampyridae.jpg',
      'insectName': 'Firefly',
      'specificName': 'Lampyridae',
      'localName': 'Alitaptap',
      'description': 'Nocturnal beetles known for their bioluminescence.',
      'color': 'Black with light-producing organs.',
      'behavior':
          'Males and females use light signals to communicate and mate.',
      'habitat': 'Found in forests, grasslands, and near water sources.',
      'specificLocation': 'Forests and riversides in Datu Odin Sinsuat.',
    },
    'wasps_hymenoptera': {
      'imagePath': 'assets/insects/wasps_hymenoptera.jpg',
      'insectName': 'Wasp',
      'specificName': 'Hymenoptera',
      'localName': 'Putakti',
      'description': 'Predatory insects with a narrow waist and stingers.',
      'color': 'Black and yellow.',
      'behavior': 'Predatory or parasitic; some species build nests.',
      'habitat': 'Found in gardens, forests, and near human settlements.',
      'specificLocation': 'Gardens and forests in Datu Odin Sinsuat.',
    },
  };
}
