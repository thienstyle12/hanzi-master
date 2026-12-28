import type { FishRarity } from '../api/economy'

export type FishCategory = 'creature' | 'item'

export type FishShape =
  | 'fish_slender'
  | 'fish_round'
  | 'fish_flying'
  | 'fish_puffer'
  | 'fish_dragon_koi'
  | 'fish_sturgeon'
  | 'dolphin'
  | 'manta'
  | 'whale_shark'
  | 'shrimp'
  | 'crab'
  | 'squid'
  | 'octopus'
  | 'jellyfish'
  | 'seahorse'
  | 'turtle'
  | 'salamander'
  | 'snail'
  | 'starfish'
  | 'urchin'
  | 'dragon'
  | 'seaweed'
  | 'shell'
  | 'pearl_clam'
  | 'coral'
  | 'conch'
  | 'anchor'
  | 'sandal'
  | 'pebble'
  | 'bamboo'
  | 'moss_branch'
  | 'orb'
  | 'jade_seal'
  | 'crown'
  | 'rubber_duck'
  | 'cattail'
  | 'ship_wheel'
  | 'barrel'
  | 'snorkel'
  | 'diving_helmet'
  | 'boot'
  | 'swordfish'

export type FishPattern =
  | 'none'
  | 'stripes'
  | 'spots'
  | 'scales'
  | 'koi'
  | 'bands'
  | 'constellation'

export interface FishArtSpec {
  category: FishCategory
  shape: FishShape
  primary: string
  secondary: string
  belly: string
  fin: string
  accent: string
  pattern?: FishPattern
  whiskers?: boolean
  glow?: boolean
  crown?: boolean
  moss?: boolean
}

// Amazon PNGs carry the detailed markings. The palette also powers fallback art.
function amazonArt(category: FishCategory, shape: FishShape, primary: string, glow = false): FishArtSpec {
  return { category, shape, primary, secondary: '#325954', belly: '#ffe6b5', fin: primary, accent: '#ffc653', glow }
}

export const amazonArtwork = {
  H4_RIVER_PRAWN: amazonArt('creature', 'shrimp', '#EAA054'),
  H4_APPLE_SNAIL: amazonArt('creature', 'snail', '#BB7139'),
  H4_PIRANHA: amazonArt('creature', 'fish_round', '#DB5334'),
  H4_CARDINAL: amazonArt('creature', 'fish_slender', '#219EE4'),
  H4_HATCHETFISH: amazonArt('creature', 'fish_slender', '#A7BACA'),
  H4_CORY: amazonArt('creature', 'fish_slender', '#D89A55'),
  H4_ANGELFISH: amazonArt('creature', 'fish_round', '#9AA6B2'),
  H4_DISCUS: amazonArt('creature', 'fish_round', '#EB8338'),
  H4_PUFFER: amazonArt('creature', 'fish_puffer', '#ECB938'),
  H4_OSCAR: amazonArt('creature', 'fish_round', '#C9652C'),
  H4_PACU: amazonArt('creature', 'fish_round', '#B9B7B4'),
  H4_PEACOCK_BASS: amazonArt('creature', 'fish_slender', '#D7A326'),
  H4_KNIFEFISH: amazonArt('creature', 'fish_slender', '#363556'),
  H4_REDTAIL: amazonArt('creature', 'fish_slender', '#CE4832'),
  H4_ZEBRA_PLECO: amazonArt('creature', 'fish_slender', '#57526D'),
  H4_STINGRAY: amazonArt('creature', 'manta', '#DDA85A'),
  H4_RIVER_TURTLE: amazonArt('creature', 'turtle', '#847D32'),
  H4_ARAPAIMA: amazonArt('creature', 'fish_sturgeon', '#A23938'),
  H4_ELECTRIC_EEL: amazonArt('creature', 'fish_slender', '#BA7B25'),
  H4_PINK_DOLPHIN: amazonArt('creature', 'dolphin', '#ED94AF'),
  H4_BLACK_CAIMAN: amazonArt('creature', 'salamander', '#454051'),
  H4_ANACONDA: amazonArt('creature', 'fish_slender', '#747734'),
  H4_RIVER_KING: amazonArt('creature', 'fish_dragon_koi', '#225EC1', true),
  H4_MOON_BOTO: amazonArt('creature', 'dolphin', '#BB95EB', true),
  H4_MANATEE: amazonArt('creature', 'whale_shark', '#906756'),
  H4_VICTORIA: amazonArt('item', 'seaweed', '#77AE28'),
  H4_DRIFTWOOD: amazonArt('item', 'moss_branch', '#815528'),
  H4_ACAI: amazonArt('item', 'orb', '#65316E'),
  H4_MACAW_FEATHER: amazonArt('item', 'cattail', '#EA403B'),
  H4_BRAZIL_NUT: amazonArt('item', 'shell', '#A15E32'),
  H4_PADDLE: amazonArt('item', 'bamboo', '#B97541'),
  H4_BASKET: amazonArt('item', 'barrel', '#B87633'),
  H4_JADE_FROG: amazonArt('item', 'jade_seal', '#29AB76'),
  H4_COMPASS: amazonArt('item', 'orb', '#DD9929'),
  H4_JAGUAR_MASK: amazonArt('item', 'crown', '#E79A22', true),
  H4_EMERALD_HEART: amazonArt('item', 'orb', '#12C98E', true),
}

export const FISH_ARTWORK_MAP: Record<string, FishArtSpec> = {
  ...amazonArtwork,
  // =========================================================================
  // HSK 1 ZONE: Ao Làng Hoàng Hôn (24 species)
  // =========================================================================
  SEAWEED: {
    category: 'item',
    shape: 'seaweed',
    primary: '#4D9E3F',
    secondary: '#7CC853',
    belly: '#2D6B2A',
    fin: '#97DC6D',
    accent: '#94A3B8',
    moss: true,
  },
  EMPTY_SHELL: {
    category: 'item',
    shape: 'shell',
    primary: '#F3DFC1',
    secondary: '#D9BA93',
    belly: '#FFF7EA',
    fin: '#C69E74',
    accent: '#E2A679',
  },
  OLD_SANDAL: {
    category: 'item',
    shape: 'sandal',
    primary: '#D4A564',
    secondary: '#9F6D34',
    belly: '#ECCD9B',
    fin: '#5C9141',
    accent: '#7E5225',
    moss: true,
  },
  MUD_SNAIL: {
    category: 'creature',
    shape: 'snail',
    primary: '#8B684C',
    secondary: '#6B4E37',
    belly: '#D8BD9E',
    fin: '#B69575',
    accent: '#4F3826',
  },
  GOBY_FISH: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#8F8267',
    secondary: '#6C6049',
    belly: '#DCD4BE',
    fin: '#B7AB8E',
    accent: '#4A4131',
    pattern: 'spots',
  },
  GRASS_SHRIMP: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#D6D982',
    secondary: '#B4BA59',
    belly: '#EEF0B8',
    fin: '#9BA245',
    accent: '#465224',
  },
  RIVER_CARP: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#9BAEC2',
    secondary: '#647C94',
    belly: '#E8EFF7',
    fin: '#7D95AD',
    accent: '#CBD8E6',
    pattern: 'scales',
  },
  TIGER_PRAWN: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#EA6B45',
    secondary: '#BD4222',
    belly: '#FCA78A',
    fin: '#D5532E',
    accent: '#2D211B',
    pattern: 'stripes',
  },
  FIELD_CRAB: {
    category: 'creature',
    shape: 'crab',
    primary: '#D95338',
    secondary: '#A6341E',
    belly: '#F69A7C',
    fin: '#E87354',
    accent: '#4E180E',
  },
  WHITE_CLAM: {
    category: 'item',
    shape: 'shell',
    primary: '#EDE9E2',
    secondary: '#C9C2B6',
    belly: '#FFFFFF',
    fin: '#B5ADA0',
    accent: '#F5D5B8',
  },
  SQUID_MINI: {
    category: 'creature',
    shape: 'squid',
    primary: '#F5B3C4',
    secondary: '#D67C97',
    belly: '#FFE2EA',
    fin: '#E995AD',
    accent: '#9A3857',
    pattern: 'spots',
  },
  TILAPIA: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#E0A83E',
    secondary: '#AD7820',
    belly: '#FCE39C',
    fin: '#F2BE59',
    accent: '#7D5411',
    pattern: 'stripes',
  },
  KOI_LOTUS: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#F9F5EF',
    secondary: '#E54E35',
    belly: '#FFFFFF',
    fin: '#FCA58E',
    accent: '#262322',
    pattern: 'koi',
    whiskers: true,
  },
  BLUE_CRAYFISH: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#2A7EC9',
    secondary: '#185492',
    belly: '#75BEFA',
    fin: '#4CA2EE',
    accent: '#0E335C',
    pattern: 'bands',
  },
  KING_CRAB_MINI: {
    category: 'creature',
    shape: 'crab',
    primary: '#D93B2B',
    secondary: '#941E14',
    belly: '#F59573',
    fin: '#F26B4B',
    accent: '#FACC15',
    pattern: 'spots',
  },
  JADE_ABALONE: {
    category: 'item',
    shape: 'conch',
    primary: '#3B9E8C',
    secondary: '#246B64',
    belly: '#99F6E4',
    fin: '#5EEAD4',
    accent: '#F5D0FE',
  },
  GOLD_SEAHORSE: {
    category: 'creature',
    shape: 'seahorse',
    primary: '#F2B830',
    secondary: '#C98312',
    belly: '#FDE68A',
    fin: '#FBBF24',
    accent: '#78350F',
    pattern: 'bands',
  },
  MOON_PEARL: {
    category: 'item',
    shape: 'pearl_clam',
    primary: '#67B8D6',
    secondary: '#3A7CA5',
    belly: '#F5FBFF',
    fin: '#A5E3F5',
    accent: '#FFFBEB',
    glow: true,
  },
  DRAGON_CARP: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#F59E0B',
    secondary: '#D9480F',
    belly: '#FEF08A',
    fin: '#FDE047',
    accent: '#9A3412',
    pattern: 'scales',
    whiskers: true,
    glow: true,
  },
  JADE_TURTLE: {
    category: 'creature',
    shape: 'turtle',
    primary: '#1E825E',
    secondary: '#12543D',
    belly: '#A7E8CB',
    fin: '#34B586',
    accent: '#6EE7B7',
    pattern: 'scales',
    glow: true,
  },
  PHOENIX_LOBSTER: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#E8431B',
    secondary: '#A61C0A',
    belly: '#FCA568',
    fin: '#FBBF24',
    accent: '#FEF08A',
    pattern: 'bands',
    glow: true,
  },
  NINE_TAIL_ORB: {
    category: 'item',
    shape: 'orb',
    primary: '#F97316',
    secondary: '#EA580C',
    belly: '#FEF3C7',
    fin: '#FDBA74',
    accent: '#FFFFFF',
    glow: true,
  },
  ANCIENT_LEVIATHAN: {
    category: 'creature',
    shape: 'dragon',
    primary: '#1D6B87',
    secondary: '#0F4359',
    belly: '#7DD3FC',
    fin: '#38BDF8',
    accent: '#FDE047',
    pattern: 'scales',
    whiskers: true,
    glow: true,
  },
  HOLYY_PEARL: {
    category: 'item',
    shape: 'jade_seal',
    primary: '#F97316',
    secondary: '#C2410C',
    belly: '#FFF7ED',
    fin: '#FACC15',
    accent: '#DC2626',
    glow: true,
  },

  // =========================================================================
  // HSK 2 ZONE: Suối Rừng Bích Ngọc (24 species)
  // =========================================================================
  H2_MOSS_BRANCH: {
    category: 'item',
    shape: 'moss_branch',
    primary: '#8A623F',
    secondary: '#5C3D24',
    belly: '#B58962',
    fin: '#54A24B',
    accent: '#82D16B',
    moss: true,
  },
  H2_RIVER_PEBBLE: {
    category: 'item',
    shape: 'pebble',
    primary: '#CFD8E3',
    secondary: '#94A3B8',
    belly: '#F1F5F9',
    fin: '#E2E8F0',
    accent: '#64748B',
  },
  H2_DRIFT_LEAF: {
    category: 'item',
    shape: 'bamboo',
    primary: '#52A347',
    secondary: '#2F752C',
    belly: '#95D977',
    fin: '#78C25B',
    accent: '#1E4D1C',
  },
  H2_STREAM_SNAIL: {
    category: 'creature',
    shape: 'snail',
    primary: '#5D7069',
    secondary: '#3C4B46',
    belly: '#BFCBC6',
    fin: '#7E918A',
    accent: '#4F9E65',
    moss: true,
  },
  H2_MINNOW: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#9EB396',
    secondary: '#6B8263',
    belly: '#E3ECD9',
    fin: '#B6C9AC',
    accent: '#3F5239',
    pattern: 'stripes',
  },
  H2_MOUNTAIN_SHRIMP: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#8ED1C8',
    secondary: '#52A89C',
    belly: '#D5F5F0',
    fin: '#A6E3DA',
    accent: '#1F5C55',
  },
  H2_STREAM_LOACH: {
    category: 'creature',
    shape: 'fish_sturgeon',
    primary: '#9A8357',
    secondary: '#6B5733',
    belly: '#E3D3B3',
    fin: '#B9A376',
    accent: '#42341B',
    pattern: 'spots',
    whiskers: true,
  },
  H2_JADE_CRAB: {
    category: 'creature',
    shape: 'crab',
    primary: '#2A9D8F',
    secondary: '#1B6B63',
    belly: '#9AE6DC',
    fin: '#52C4B6',
    accent: '#0E423C',
  },
  H2_ROCK_PRAWN: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#3B947E',
    secondary: '#206353',
    belly: '#9AE0CF',
    fin: '#63C2AA',
    accent: '#133F34',
    pattern: 'bands',
  },
  H2_SILVER_MULLET: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#CBD5E1',
    secondary: '#7C8FA6',
    belly: '#F8FAFC',
    fin: '#94A3B8',
    accent: '#475569',
    pattern: 'scales',
  },
  H2_RIVER_MUSSEL: {
    category: 'item',
    shape: 'pearl_clam',
    primary: '#526D7A',
    secondary: '#334854',
    belly: '#E0F2FE',
    fin: '#93C5FD',
    accent: '#F1F5F9',
  },
  H2_RED_TAIL_CARP: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#A8B8C8',
    secondary: '#697A8C',
    belly: '#EEF2F7',
    fin: '#E63946',
    accent: '#FF6B6B',
    pattern: 'scales',
  },
  H2_JADE_TROUT: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#38A89D',
    secondary: '#1F6E68',
    belly: '#C4F2EB',
    fin: '#7AD9CE',
    accent: '#FB923C',
    pattern: 'spots',
  },
  H2_GOLD_BARBEL: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#E5B23E',
    secondary: '#B37E18',
    belly: '#FEF0B3',
    fin: '#F7CC63',
    accent: '#784E07',
    pattern: 'scales',
  },
  H2_MOSS_TORTOISE: {
    category: 'creature',
    shape: 'turtle',
    primary: '#4E8C4A',
    secondary: '#2F5E2D',
    belly: '#BCE3B6',
    fin: '#6FB569',
    accent: '#9AE66E',
    pattern: 'spots',
    moss: true,
  },
  H2_CRYSTAL_CRAB: {
    category: 'creature',
    shape: 'crab',
    primary: '#7DD3FC',
    secondary: '#38BDF8',
    belly: '#E0F2FE',
    fin: '#BAE6FD',
    accent: '#0369A1',
    pattern: 'spots',
  },
  H2_GIANT_RIVER_LOBSTER: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#0F9D8A',
    secondary: '#096157',
    belly: '#7DE8D7',
    fin: '#34D399',
    accent: '#064E3B',
    pattern: 'bands',
  },
  H2_WATERFALL_KOI: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#F8FAFC',
    secondary: '#0EA5E9',
    belly: '#FFFFFF',
    fin: '#38BDF8',
    accent: '#F59E0B',
    pattern: 'koi',
    whiskers: true,
    glow: true,
  },
  H2_BAMBOO_SALAMANDER: {
    category: 'creature',
    shape: 'salamander',
    primary: '#32A86E',
    secondary: '#1B6E47',
    belly: '#B7F0D3',
    fin: '#6EE7B7',
    accent: '#FDE047',
    pattern: 'spots',
    glow: true,
  },
  H2_EMERALD_PEARL: {
    category: 'item',
    shape: 'orb',
    primary: '#10B981',
    secondary: '#047857',
    belly: '#D1FAE5',
    fin: '#6EE7B7',
    accent: '#FFFFFF',
    glow: true,
  },
  H2_SPIRIT_STURGEON: {
    category: 'creature',
    shape: 'fish_sturgeon',
    primary: '#4B6B82',
    secondary: '#283F52',
    belly: '#CBD5E1',
    fin: '#7BA3BF',
    accent: '#E0F2FE',
    pattern: 'spots',
    whiskers: true,
    glow: true,
  },
  H2_WATERFALL_SPIRIT_KOI: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#6EE7B7',
    secondary: '#059669',
    belly: '#ECFDF5',
    fin: '#A7F3D0',
    accent: '#FDE047',
    pattern: 'scales',
    whiskers: true,
    glow: true,
  },
  H2_JADE_FOREST_DRAGON: {
    category: 'creature',
    shape: 'dragon',
    primary: '#10B981',
    secondary: '#065F46',
    belly: '#A7F3D0',
    fin: '#34D399',
    accent: '#FEF08A',
    pattern: 'scales',
    whiskers: true,
    glow: true,
  },
  H2_HOLYY_JADE_SEAL: {
    category: 'item',
    shape: 'jade_seal',
    primary: '#10B981',
    secondary: '#065F46',
    belly: '#ECFDF5',
    fin: '#FBBF24',
    accent: '#DC2626',
    glow: true,
  },

  // =========================================================================
  // HSK 3 ZONE: Đảo Biển San Hô (24 species)
  // =========================================================================
  H3_KELP_RIBBON: {
    category: 'item',
    shape: 'seaweed',
    primary: '#1B8A6B',
    secondary: '#37B892',
    belly: '#0F5C47',
    fin: '#6EE7B7',
    accent: '#94A3B8',
  },
  H3_CORAL_SHARD: {
    category: 'item',
    shape: 'coral',
    primary: '#F48472',
    secondary: '#F9B49F',
    belly: '#FFF1EC',
    fin: '#60A5FA',
    accent: '#FACC15',
  },
  H3_STARFISH_MINI: {
    category: 'creature',
    shape: 'starfish',
    primary: '#F4A236',
    secondary: '#D17815',
    belly: '#FDE68A',
    fin: '#FBBF24',
    accent: '#FFFBEB',
    pattern: 'spots',
  },
  H3_CONCH_EMPTY: {
    category: 'item',
    shape: 'conch',
    primary: '#D98CA8',
    secondary: '#A65475',
    belly: '#FBE4EC',
    fin: '#E9AEC4',
    accent: '#7A3552',
  },
  H3_ANCHOR_RUSTY: {
    category: 'item',
    shape: 'anchor',
    primary: '#879BAE',
    secondary: '#566A7D',
    belly: '#CBD5E1',
    fin: '#C2824E',
    accent: '#4A7C59',
    moss: true,
  },
  H3_SEA_URCHIN: {
    category: 'creature',
    shape: 'urchin',
    primary: '#5B3E7A',
    secondary: '#382252',
    belly: '#A78BFA',
    fin: '#7C3AED',
    accent: '#FDE68A',
  },
  H3_CLOWNFISH: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#F96B2B',
    secondary: '#C94412',
    belly: '#FFFFFF',
    fin: '#FB923C',
    accent: '#1F2937',
    pattern: 'bands',
  },
  H3_FLYING_FISH: {
    category: 'creature',
    shape: 'fish_flying',
    primary: '#3B82F6',
    secondary: '#1D4ED8',
    belly: '#E0F2FE',
    fin: '#7DD3FC',
    accent: '#1E3A8A',
    pattern: 'none',
  },
  H3_BLUE_SWIM_CRAB: {
    category: 'creature',
    shape: 'crab',
    primary: '#2E86DE',
    secondary: '#165394',
    belly: '#BAE6FD',
    fin: '#60A5FA',
    accent: '#0C3566',
    pattern: 'spots',
  },
  H3_CORAL_SQUID: {
    category: 'creature',
    shape: 'squid',
    primary: '#EC4899',
    secondary: '#9D174D',
    belly: '#FCE7F3',
    fin: '#F472B6',
    accent: '#FBBF24',
    pattern: 'spots',
  },
  H3_TROPICAL_PUFFER: {
    category: 'creature',
    shape: 'fish_puffer',
    primary: '#FACC15',
    secondary: '#CA8A04',
    belly: '#FEF9C3',
    fin: '#FDE047',
    accent: '#713F12',
    pattern: 'spots',
  },
  H3_MACKEREL_SILVER: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#3B9AC2',
    secondary: '#1A5E82',
    belly: '#E2F2FA',
    fin: '#67B8D6',
    accent: '#0E3B57',
    pattern: 'stripes',
  },
  H3_OCTOPUS_REEF: {
    category: 'creature',
    shape: 'octopus',
    primary: '#E64B50',
    secondary: '#A62328',
    belly: '#FECDD3',
    fin: '#FB7185',
    accent: '#FFF1F2',
    pattern: 'spots',
  },
  H3_SEA_TURTLE_AZURE: {
    category: 'creature',
    shape: 'turtle',
    primary: '#0EA5E9',
    secondary: '#0369A1',
    belly: '#BAE6FD',
    fin: '#38BDF8',
    accent: '#E0F2FE',
    pattern: 'scales',
  },
  H3_RAINBOW_LOBSTER: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#8B5CF6',
    secondary: '#5B21B6',
    belly: '#FDE047',
    fin: '#F43F5E',
    accent: '#38BDF8',
    pattern: 'bands',
  },
  H3_PEARL_OYSTER: {
    category: 'item',
    shape: 'pearl_clam',
    primary: '#38BDF8',
    secondary: '#0284C7',
    belly: '#FEF9C3',
    fin: '#EC4899',
    accent: '#FFFFFF',
    glow: true,
  },
  H3_BOTTLENOSE_MINI: {
    category: 'creature',
    shape: 'dolphin',
    primary: '#6AA8BC',
    secondary: '#39738E',
    belly: '#DBF2D6',
    fin: '#498398',
    accent: '#264458',
  },
  H3_MANTA_RAY: {
    category: 'creature',
    shape: 'manta',
    primary: '#334E68',
    secondary: '#203B54',
    belly: '#D4EBD8',
    fin: '#50778B',
    accent: '#A3E3D7',
    pattern: 'spots',
    glow: true,
  },
  H3_CROWN_JELLYFISH: {
    category: 'creature',
    shape: 'jellyfish',
    primary: '#C084FC',
    secondary: '#7E22CE',
    belly: '#F5D0FE',
    fin: '#E879F9',
    accent: '#FEF08A',
    pattern: 'spots',
    crown: true,
    glow: true,
  },
  H3_GOLDEN_SEAHORSE: {
    category: 'creature',
    shape: 'seahorse',
    primary: '#FBBF24',
    secondary: '#B45309',
    belly: '#FEF3C7',
    fin: '#FDE047',
    accent: '#FFFBEB',
    pattern: 'scales',
    crown: true,
    glow: true,
  },
  H3_SHARK_WHALE: {
    category: 'creature',
    shape: 'whale_shark',
    primary: '#457089',
    secondary: '#2C5068',
    belly: '#BAE3CE',
    fin: '#345D73',
    accent: '#C2DDD6',
    pattern: 'constellation',
    glow: true,
  },
  H3_TRIDENT_PEARL: {
    category: 'item',
    shape: 'orb',
    primary: '#0EA5E9',
    secondary: '#0369A1',
    belly: '#E0F2FE',
    fin: '#38BDF8',
    accent: '#FEF08A',
    glow: true,
  },
  H3_ABYSSAL_LEVIATHAN: {
    category: 'creature',
    shape: 'dragon',
    primary: '#6366F1',
    secondary: '#3730A3',
    belly: '#C7D2FE',
    fin: '#38BDF8',
    accent: '#FDE047',
    pattern: 'scales',
    whiskers: true,
    glow: true,
  },
  H3_HOLYY_OCEAN_CROWN: {
    category: 'item',
    shape: 'crown',
    primary: '#F59E0B',
    secondary: '#B45309',
    belly: '#FEF08A',
    fin: '#0EA5E9',
    accent: '#F97316',
    glow: true,
  },

  // =========================================================================
  // EXPANSION +12 SPECIES PER ZONE (HSK1 / HSK2 / HSK3 -> 36 per zone)
  // =========================================================================
  // --- HSK 1 (+12) ---
  RUBBER_DUCK: {
    category: 'item',
    shape: 'rubber_duck',
    primary: '#FDE047',
    secondary: '#EAB308',
    belly: '#FEF08A',
    fin: '#FACC15',
    accent: '#F97316',
  },
  CATTAIL_REED: {
    category: 'item',
    shape: 'cattail',
    primary: '#4ADE80',
    secondary: '#16A34A',
    belly: '#94A3B8',
    fin: '#D97706',
    accent: '#92400E',
  },
  TINY_TADPOLE: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#334155',
    secondary: '#1E293B',
    belly: '#CBD5E1',
    fin: '#475569',
    accent: '#0F172A',
    pattern: 'none',
  },
  POND_CATFISH: {
    category: 'creature',
    shape: 'fish_sturgeon',
    primary: '#57534E',
    secondary: '#44403C',
    belly: '#D6D3D1',
    fin: '#78716C',
    accent: '#292524',
    pattern: 'none',
    whiskers: true,
  },
  SNAKEHEAD_FISH: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#657153',
    secondary: '#3F4A32',
    belly: '#E7E5E4',
    fin: '#84946C',
    accent: '#292524',
    pattern: 'spots',
  },
  APPLE_SNAIL_GOLD: {
    category: 'creature',
    shape: 'snail',
    primary: '#F59E0B',
    secondary: '#D97706',
    belly: '#FEF3C7',
    fin: '#FBBF24',
    accent: '#92400E',
  },
  BETTA_LOTUS: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#2563EB',
    secondary: '#1D4ED8',
    belly: '#DBEAFE',
    fin: '#A855F7',
    accent: '#EC4899',
    pattern: 'bands',
  },
  SUNSET_GOLDFISH: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#FB923C',
    secondary: '#EA580C',
    belly: '#FEF08A',
    fin: '#FDE047',
    accent: '#C2410C',
    pattern: 'koi',
  },
  LOTUS_FROG: {
    category: 'creature',
    shape: 'salamander',
    primary: '#22C55E',
    secondary: '#16A34A',
    belly: '#FEF9C3',
    fin: '#4ADE80',
    accent: '#15803D',
    pattern: 'spots',
  },
  GOLDEN_EEL: {
    category: 'creature',
    shape: 'dragon',
    primary: '#F59E0B',
    secondary: '#D97706',
    belly: '#FEF9C3',
    fin: '#FDE047',
    accent: '#B45309',
    pattern: 'scales',
    glow: true,
  },
  SUNSET_CRYSTAL_CLAM: {
    category: 'item',
    shape: 'pearl_clam',
    primary: '#FB7185',
    secondary: '#E11D48',
    belly: '#FFE4E6',
    fin: '#FDA4AF',
    accent: '#FEF9C3',
    glow: true,
  },
  AURORA_LOTUS_KOI: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#F472B6',
    secondary: '#DB2777',
    belly: '#FCE7F3',
    fin: '#FBBF24',
    accent: '#38BDF8',
    pattern: 'constellation',
    whiskers: true,
    glow: true,
  },

  // --- HSK 2 (+12) ---
  H2_RAIN_BOOT: {
    category: 'item',
    shape: 'boot',
    primary: '#F5A97F',
    secondary: '#D97757',
    belly: '#FFF7ED',
    fin: '#22C55E',
    accent: '#7C2D12',
    moss: true,
  },
  H2_WOODEN_CUP: {
    category: 'item',
    shape: 'barrel',
    primary: '#B45309',
    secondary: '#78350F',
    belly: '#FDE68A',
    fin: '#92400E',
    accent: '#451A03',
  },
  H2_WATER_STRIDER: {
    category: 'creature',
    shape: 'crab',
    primary: '#1E3A5F',
    secondary: '#0F172A',
    belly: '#93C5FD',
    fin: '#38BDF8',
    accent: '#0284C7',
  },
  H2_NEON_TETRA: {
    category: 'creature',
    shape: 'fish_slender',
    primary: '#94A3B8',
    secondary: '#06B6D4',
    belly: '#F1F5F9',
    fin: '#EF4444',
    accent: '#0891B2',
    pattern: 'bands',
  },
  H2_BAMBOO_SHRIMP: {
    category: 'creature',
    shape: 'shrimp',
    primary: '#10B981',
    secondary: '#047857',
    belly: '#D1FAE5',
    fin: '#34D399',
    accent: '#065F46',
    pattern: 'stripes',
  },
  H2_CREEK_PERCH: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#84A955',
    secondary: '#3F6212',
    belly: '#ECFCCB',
    fin: '#A3E635',
    accent: '#365314',
    pattern: 'stripes',
  },
  H2_ANGEL_DISCUS: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#38BDF8',
    secondary: '#1D4ED8',
    belly: '#E0F2FE',
    fin: '#7DD3FC',
    accent: '#1E40AF',
    pattern: 'bands',
  },
  H2_VIOLET_BETTA: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#7C3AED',
    secondary: '#5B21B6',
    belly: '#EDE9FE',
    fin: '#C084FC',
    accent: '#4C1D95',
    pattern: 'spots',
  },
  H2_MOSS_AMMONITE: {
    category: 'item',
    shape: 'conch',
    primary: '#C084FC',
    secondary: '#7E22CE',
    belly: '#F3E8FF',
    fin: '#22C55E',
    accent: '#15803D',
    moss: true,
  },
  H2_SILVER_AROWANA: {
    category: 'creature',
    shape: 'fish_sturgeon',
    primary: '#E2E8F0',
    secondary: '#94A3B8',
    belly: '#FFFFFF',
    fin: '#38BDF8',
    accent: '#0284C7',
    pattern: 'scales',
    whiskers: true,
    glow: true,
  },
  H2_BAMBOO_CROWN_TURTLE: {
    category: 'creature',
    shape: 'turtle',
    primary: '#EAB308',
    secondary: '#A16207',
    belly: '#FEF9C3',
    fin: '#15803D',
    accent: '#22C55E',
    pattern: 'scales',
    glow: true,
  },
  H2_MIST_PHOENIX_FISH: {
    category: 'creature',
    shape: 'fish_flying',
    primary: '#F0F9FF',
    secondary: '#BAE6FD',
    belly: '#FFFFFF',
    fin: '#FB923C',
    accent: '#FDE047',
    pattern: 'constellation',
    glow: true,
  },

  // --- HSK 3 (+12) ---
  H3_SHIP_WHEEL: {
    category: 'item',
    shape: 'ship_wheel',
    primary: '#854D0E',
    secondary: '#713F12',
    belly: '#D97706',
    fin: '#22C55E',
    accent: '#451A03',
    moss: true,
  },
  H3_SUNKEN_BARREL: {
    category: 'item',
    shape: 'barrel',
    primary: '#78350F',
    secondary: '#451A03',
    belly: '#334155',
    fin: '#15803D',
    accent: '#0F172A',
    moss: true,
  },
  H3_SNORKEL_MASK: {
    category: 'item',
    shape: 'snorkel',
    primary: '#0284C7',
    secondary: '#0369A1',
    belly: '#BAE6FD',
    fin: '#38BDF8',
    accent: '#1E293B',
  },
  H3_BUTTERFLY_FISH: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#FEFCE8',
    secondary: '#EAB308',
    belly: '#FFFFFF',
    fin: '#FACC15',
    accent: '#1E293B',
    pattern: 'stripes',
  },
  H3_BLUE_TANG: {
    category: 'creature',
    shape: 'fish_round',
    primary: '#1D4ED8',
    secondary: '#0F172A',
    belly: '#DBEAFE',
    fin: '#FACC15',
    accent: '#1E3A8A',
    pattern: 'bands',
  },
  H3_HERMIT_CRAB: {
    category: 'creature',
    shape: 'snail',
    primary: '#9A3412',
    secondary: '#7C2D12',
    belly: '#FFEDD5',
    fin: '#F97316',
    accent: '#EA580C',
  },
  H3_DIVING_HELMET: {
    category: 'item',
    shape: 'diving_helmet',
    primary: '#B45309',
    secondary: '#78350F',
    belly: '#1E293B',
    fin: '#F59E0B',
    accent: '#38BDF8',
    glow: true,
  },
  H3_SWORDFISH_BLUE: {
    category: 'creature',
    shape: 'swordfish',
    primary: '#1D4ED8',
    secondary: '#1E3A8A',
    belly: '#F8FAFC',
    fin: '#38BDF8',
    accent: '#0F172A',
    pattern: 'stripes',
  },
  H3_LIONFISH_CORAL: {
    category: 'creature',
    shape: 'fish_dragon_koi',
    primary: '#DC2626',
    secondary: '#991B1B',
    belly: '#FFF1F2',
    fin: '#FCA5A5',
    accent: '#7F1D1D',
    pattern: 'stripes',
  },
  H3_GREAT_WHITE_MINI: {
    category: 'creature',
    shape: 'whale_shark',
    primary: '#516D82',
    secondary: '#324E66',
    belly: '#D8EBD8',
    fin: '#416178',
    accent: '#163447',
    pattern: 'none',
    glow: true,
  },
  H3_SUNFISH_OCEAN: {
    category: 'creature',
    shape: 'fish_puffer',
    primary: '#64748B',
    secondary: '#475569',
    belly: '#F1F5F9',
    fin: '#94A3B8',
    accent: '#E2E8F0',
    pattern: 'spots',
    glow: true,
  },
  H3_CELESTIAL_UNICORN_SEAHORSE: {
    category: 'creature',
    shape: 'seahorse',
    primary: '#F9A8D4',
    secondary: '#EC4899',
    belly: '#FDF2F8',
    fin: '#F472B6',
    accent: '#FACC15',
    pattern: 'constellation',
    glow: true,
  },
}

const FALLBACK_SPEC: FishArtSpec = {
  category: 'creature',
  shape: 'fish_slender',
  primary: '#60A5FA',
  secondary: '#2563EB',
  belly: '#EFF6FF',
  fin: '#93C5FD',
  accent: '#1E3A8A',
  pattern: 'none',
}

export function getFishArtSpec(code?: string | null): FishArtSpec {
  if (!code) return FALLBACK_SPEC
  return FISH_ARTWORK_MAP[code] ?? FALLBACK_SPEC
}

export type ShinyThemeKey =
  | 'bioluminescent'
  | 'royal_gold'
  | 'cosmic_nebula'
  | 'sakura_crystal'
  | 'emerald_glow'
  | 'frost_diamond'

export type ShinyAccessoryType = 'crown' | 'halo' | 'wizard_hat' | 'bow' | 'shades' | 'tiara'

export interface ShinyArtSpec extends FishArtSpec {
  shinyTheme: ShinyThemeKey
  shinyAccessory: ShinyAccessoryType
  shinyAuraA: string
  shinyAuraB: string
  shinyLabelVi: string
}

const SHINY_THEMES: Array<{
  key: ShinyThemeKey
  accessory: ShinyAccessoryType
  primary: string
  secondary: string
  belly: string
  fin: string
  accent: string
  auraA: string
  auraB: string
  labelVi: string
}> = [
  {
    key: 'bioluminescent',
    accessory: 'halo',
    primary: '#06B6D4',
    secondary: '#6D28D9',
    belly: '#CFFAFE',
    fin: '#22D3EE',
    accent: '#FDE047',
    auraA: '#22D3EE',
    auraB: '#A855F7',
    labelVi: 'Dạ Quang Neon',
  },
  {
    key: 'royal_gold',
    accessory: 'crown',
    primary: '#FBBF24',
    secondary: '#B45309',
    belly: '#FEF9C3',
    fin: '#FDE047',
    accent: '#EF4444',
    auraA: '#FDE047',
    auraB: '#F97316',
    labelVi: 'Hoàng Kim Đế Vương',
  },
  {
    key: 'cosmic_nebula',
    accessory: 'wizard_hat',
    primary: '#8B5CF6',
    secondary: '#312E81',
    belly: '#F3E8FF',
    fin: '#EC4899',
    accent: '#38BDF8',
    auraA: '#C084FC',
    auraB: '#EC4899',
    labelVi: 'Ngân Hà Tinh Tú',
  },
  {
    key: 'sakura_crystal',
    accessory: 'bow',
    primary: '#F472B6',
    secondary: '#BE185D',
    belly: '#FFF1F2',
    fin: '#FBCFE8',
    accent: '#FACC15',
    auraA: '#F472B6',
    auraB: '#FDA4AF',
    labelVi: 'Anh Đào Pha Lê',
  },
  {
    key: 'emerald_glow',
    accessory: 'shades',
    primary: '#10B981',
    secondary: '#065F46',
    belly: '#D1FAE5',
    fin: '#34D399',
    accent: '#FEF08A',
    auraA: '#34D399',
    auraB: '#A3E635',
    labelVi: 'Lục Bảo Phát Sáng',
  },
  {
    key: 'frost_diamond',
    accessory: 'tiara',
    primary: '#38BDF8',
    secondary: '#0369A1',
    belly: '#F0F9FF',
    fin: '#BAE6FD',
    accent: '#E879F9',
    auraA: '#7DD3FC',
    auraB: '#E879F9',
    labelVi: 'Bạch Kim Băng Giá',
  },
]

export function getShinyArtSpec(code?: string | null): ShinyArtSpec {
  const base = getFishArtSpec(code)
  const str = code ?? 'DEFAULT'
  let hash = 0
  for (let i = 0; i < str.length; i++) {
    hash = (hash * 31 + str.charCodeAt(i)) >>> 0
  }
  const theme = SHINY_THEMES[hash % SHINY_THEMES.length]!
  return {
    ...base,
    primary: theme.primary,
    secondary: theme.secondary,
    belly: theme.belly,
    fin: theme.fin,
    accent: theme.accent,
    glow: true,
    crown: true,
    shinyTheme: theme.key,
    shinyAccessory: theme.accessory,
    shinyAuraA: theme.auraA,
    shinyAuraB: theme.auraB,
    shinyLabelVi: theme.labelVi,
  }
}

export function getRarityStars(rarity: FishRarity): number {
  switch (rarity) {
    case 'MYTHIC':
      return 5
    case 'SUPER_RARE':
      return 4
    case 'RARE':
      return 3
    case 'COMMON':
      return 2
    default:
      return 1
  }
}
