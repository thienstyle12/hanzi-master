package com.hanzimaster.economy;

import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

public final class FishCatalog {

    private FishCatalog() {
    }

    public enum FishRarity {
        JUNK("Cùi bắp", "55%", 1),
        COMMON("Thường", "30%", 2),
        RARE("Hiếm", "10%", 3),
        SUPER_RARE("Siêu hiếm", "4.9%", 4),
        MYTHIC("Bí ẩn", "0.1%", 5);

        private final String labelVi;
        private final String rateLabel;
        private final int tierRank;

        FishRarity(String labelVi, String rateLabel, int tierRank) {
            this.labelVi = labelVi;
            this.rateLabel = rateLabel;
            this.tierRank = tierRank;
        }

        public String getLabelVi() {
            return labelVi;
        }

        public String getRateLabel() {
            return rateLabel;
        }

        public int getTierRank() {
            return tierRank;
        }
    }

    public record FishSpec(
            String code,
            String nameVi,
            String emoji,
            FishRarity rarity,
            int sellPrice,
            String loreVi,
            String zoneCode,
            String zoneNameVi
    ) {
    }

    public static final int BAIT_PRICE = 20;
    public static final int PREMIUM_BAIT_PRICE = 50;
    public static final int MAX_BAIT_PURCHASE = 99;
    public static final int SHINY_SELL_MULTIPLIER = 3;
    public static final int LUCK_POTION_DURATION_MINUTES = 15;
    public static final String ZONE_HSK1 = "HSK1";
    public static final String ZONE_HSK2 = "HSK2";
    public static final String ZONE_HSK3 = "HSK3";
    public static final String ZONE_HSK4 = "HSK4";

    private static final String ZONE_NAME_HSK1 = "Ao Làng Hoàng Hôn";
    private static final String ZONE_NAME_HSK2 = "Suối Rừng Bích Ngọc";
    private static final String ZONE_NAME_HSK3 = "Đảo Biển San Hô";

    private static final String ZONE_NAME_HSK4 = "Rừng Rậm Amazon";

    private static final Set<String> ITEM_CODES = Set.of(
            "SEAWEED", "EMPTY_SHELL", "OLD_SANDAL", "WHITE_CLAM", "JADE_ABALONE",
            "MOON_PEARL", "NINE_TAIL_ORB", "HOLYY_PEARL",
            "RUBBER_DUCK", "CATTAIL_REED", "SUNSET_CRYSTAL_CLAM",
            "H2_MOSS_BRANCH", "H2_RIVER_PEBBLE", "H2_DRIFT_LEAF", "H2_RIVER_MUSSEL",
            "H2_EMERALD_PEARL", "H2_HOLYY_JADE_SEAL",
            "H2_RAIN_BOOT", "H2_WOODEN_CUP", "H2_MOSS_AMMONITE",
            "H3_KELP_RIBBON", "H3_CORAL_SHARD", "H3_CONCH_EMPTY", "H3_ANCHOR_RUSTY",
            "H3_PEARL_OYSTER", "H3_TRIDENT_PEARL", "H3_HOLYY_OCEAN_CROWN",
            "H3_SHIP_WHEEL", "H3_SUNKEN_BARREL", "H3_SNORKEL_MASK", "H3_DIVING_HELMET",
            "H4_VICTORIA", "H4_DRIFTWOOD", "H4_ACAI", "H4_MACAW_FEATHER", "H4_BRAZIL_NUT",
            "H4_PADDLE", "H4_BASKET", "H4_JADE_FROG", "H4_COMPASS",
            "H4_JAGUAR_MASK", "H4_EMERALD_HEART"
    );

    private static final List<FishSpec> ALL_FISH = List.of(
            // =====================================================================
            // HSK 1 ZONE: Ao Làng Hoàng Hôn (36 species)
            // =====================================================================
            // JUNK (55%) - Sell price equals 10 Xu bait price!
            new FishSpec("SEAWEED", "Rong biển xanh", "🌿", FishRarity.JUNK, 10, "Một bó rong hồ mềm mại quấn vào lưỡi câu.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("EMPTY_SHELL", "Vỏ sò rỗng", "🐚", FishRarity.JUNK, 10, "Vỏ sò trắng phát ra tiếng sóng hồ rì rào.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("OLD_SANDAL", "Dép rơm cổ", "🩴", FishRarity.JUNK, 10, "Chiếc dép thất lạc dưới đáy hồ tự bao giờ.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("MUD_SNAIL", "Ốc bùn nhỏ", "🐌", FishRarity.JUNK, 10, "Chú ốc nhỏ chậm rãi bám lên phao câu.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("GOBY_FISH", "Cá bống nhí", "🐟", FishRarity.JUNK, 10, "Chú cá bống bé xíu hay đi lạc vào ổ mồi.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("GRASS_SHRIMP", "Tép đồng", "🦐", FishRarity.JUNK, 10, "Chú tép nhỏ trong suốt nhảy tanh tách.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("RUBBER_DUCK", "Vịt cao su vàng", "🦆", FishRarity.JUNK, 10, "Chú vịt cao su trôi từ đâu tới, bóp nhẹ kêu chút chít.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("CATTAIL_REED", "Bông cỏ nến ven ao", "🌾", FishRarity.JUNK, 10, "Khóm cỏ nến nâu mọc um tùm sát mép ao làng.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("TINY_TADPOLE", "Nòng nọc tinh nghịch", "🐟", FishRarity.JUNK, 10, "Bé nòng nọc đen nhỏ xíu quẫy đuôi cực nhanh.", ZONE_HSK1, ZONE_NAME_HSK1),

            // COMMON (30%)
            new FishSpec("RIVER_CARP", "Cá chép bạc", "🐟", FishRarity.COMMON, 22, "Cá chép khỏe khoắn vảy bạc lấp lánh dưới nắng chiều.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("TIGER_PRAWN", "Tôm sú vằn", "🦐", FishRarity.COMMON, 24, "Tôm sú tươi rói với những đường vằn đen rõ nét.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("FIELD_CRAB", "Cua đồng càng đỏ", "🦀", FishRarity.COMMON, 25, "Chú cua đồng khỏe khoắn giơ đôi càng kẹp mồi.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("WHITE_CLAM", "Nghêu trắng", "🦪", FishRarity.COMMON, 22, "Con nghêu mập mạp nằm im dưới lớp cát mịn.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("SQUID_MINI", "Mực ống non", "🦑", FishRarity.COMMON, 26, "Chú mực ống phun nhẹ bọt nước khi lên bờ.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("TILAPIA", "Cá rô phi vàng", "🐠", FishRarity.COMMON, 24, "Cá rô phi thân tròn béo múp quen thuộc.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("POND_CATFISH", "Cá trê đồng râu dài", "🐟", FishRarity.COMMON, 25, "Cá trê da trơn râu dài, hay rúc dưới lớp bùn mát.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("SNAKEHEAD_FISH", "Cá lóc bông đồng quê", "🐟", FishRarity.COMMON, 27, "Cá lóc khỏe khoắn, thân lốm đốm vân đen nâu đặc trưng.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("APPLE_SNAIL_GOLD", "Ốc bươu vàng óng", "🐌", FishRarity.COMMON, 23, "Ốc vỏ tròn màu hổ phách bám dưới lá sen.", ZONE_HSK1, ZONE_NAME_HSK1),

            // RARE (10%)
            new FishSpec("KOI_LOTUS", "Cá Koi Liên Hoa", "🐠", FishRarity.RARE, 55, "Cá Koi đỏ trắng tượng trưng cho sự kiên trì học tập.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("BLUE_CRAYFISH", "Tôm hùm đất xanh", "🦞", FishRarity.RARE, 60, "Lớp vỏ xanh lam hiếm gặp ánh lên sắc ngọc.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("KING_CRAB_MINI", "Cua hoàng đế nhỏ", "🦀", FishRarity.RARE, 65, "Chiến lợi phẩm quý giá từ vùng nước sâu.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("JADE_ABALONE", "Bào ngư ngọc", "🐚", FishRarity.RARE, 58, "Lớp xà cừ bên trong óng ánh bảy sắc cầu vồng.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("GOLD_SEAHORSE", "Cá ngựa vàng", "🐡", FishRarity.RARE, 62, "Sinh vật nhỏ duyên dáng hiếm khi lộ diện.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("BETTA_LOTUS", "Cá xiêm đuôi lụa", "🐠", FishRarity.RARE, 64, "Đuôi cá xòe rộng như dải lụa xanh tím óng ả.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("SUNSET_GOLDFISH", "Cá vàng hoàng hôn", "🐠", FishRarity.RARE, 58, "Thân tròn cam đỏ rực rỡ như ánh chiều tà trên ao.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("LOTUS_FROG", "Ếch xanh lá sen", "🐸", FishRarity.RARE, 66, "Chú ếch xanh biếc thích ngồi trên lá sen nghe Holyy đọc Hán tự.", ZONE_HSK1, ZONE_NAME_HSK1),

            // SUPER_RARE (4.9%)
            new FishSpec("MOON_PEARL", "Ngọc trai ánh trăng", "🫧", FishRarity.SUPER_RARE, 150, "Viên ngọc trai tự nhiên tỏa sáng dịu mắt trong đêm.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("DRAGON_CARP", "Cá chép hóa rồng", "🐉", FishRarity.SUPER_RARE, 165, "Vảy vàng rực rỡ — biểu tượng vượt vũ môn thành công.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("JADE_TURTLE", "Rùa ngọc bích", "🐢", FishRarity.SUPER_RARE, 160, "Cụ rùa mai ngọc mang lại may mắn trường thọ.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("PHOENIX_LOBSTER", "Tôm hùm phượng hoàng", "🦞", FishRarity.SUPER_RARE, 180, "Sắc đỏ cam rực như ngọn lửa của Holyy.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("GOLDEN_EEL", "Lươn vàng cổ tích", "🐉", FishRarity.SUPER_RARE, 170, "Thân dài ánh kim lấp lánh, cực khó bắt gặp ban ngày.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("SUNSET_CRYSTAL_CLAM", "Trai hoàng hôn ngũ sắc", "🦪", FishRarity.SUPER_RARE, 175, "Vỏ trai ánh sắc cầu vồng giấu viên châu ấm áp bên trong.", ZONE_HSK1, ZONE_NAME_HSK1),

            // MYTHIC (0.1%)
            new FishSpec("NINE_TAIL_ORB", "Long Châu Cửu Vĩ", "🔮", FishRarity.MYTHIC, 888, "Bảo vật truyền thuyết kết tinh linh khí hồ thiêng suốt nghìn năm.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("ANCIENT_LEVIATHAN", "Thủy Long Cổ Đại", "🐲", FishRarity.MYTHIC, 999, "Thần thú trấn giữ đáy hồ sâu, chỉ người cực kỳ tinh thông mới câu được.", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("HOLYY_PEARL", "Ngọc Trai Hồ Ly Huyền Thoại", "🦊", FishRarity.MYTHIC, 1200, "Báu vật tối thượng mang ấn triện hồ ly Holyy phát sáng rực rỡ!", ZONE_HSK1, ZONE_NAME_HSK1),
            new FishSpec("AURORA_LOTUS_KOI", "Cẩm Lý Liên Hoa Thần", "🏮", FishRarity.MYTHIC, 1100, "Cá Koi huyền thoại mang hoa văn cánh sen phát sáng dưới đáy ao.", ZONE_HSK1, ZONE_NAME_HSK1),

            // =====================================================================
            // HSK 2 ZONE: Suối Rừng Bích Ngọc (36 species)
            // =====================================================================
            // JUNK (55%)
            new FishSpec("H2_MOSS_BRANCH", "Nhánh rêu suối", "🌿", FishRarity.JUNK, 12, "Nhánh rêu xanh mướt trôi theo dòng suối rừng.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_RIVER_PEBBLE", "Cuội trắng lòng suối", "🪨", FishRarity.JUNK, 12, "Viên đá cuội tròn nhẵn lấp lánh dưới làn nước mát.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_DRIFT_LEAF", "Lá trúc rụng", "🎋", FishRarity.JUNK, 12, "Chiếc lá trúc xanh từ rừng vương lên lưỡi câu.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_STREAM_SNAIL", "Ốc đá khe suối", "🐚", FishRarity.JUNK, 12, "Chú ốc đá bám chặt vào khe đá rêu phong.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_MINNOW", "Cá đòng đong suối", "🐟", FishRarity.JUNK, 12, "Chú cá nhỏ bơi thành đàn dọc bờ suối cạn.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_MOUNTAIN_SHRIMP", "Tép suối trong", "🦐", FishRarity.JUNK, 12, "Tép suối nhảy tanh tách trong làn nước ngọt.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_RAIN_BOOT", "Ủng đi mưa lạc dòng", "👢", FishRarity.JUNK, 12, "Chiếc ủng chấm bi ai đó đánh rơi bên bờ suối rừng.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_WOODEN_CUP", "Chén gỗ rừng trúc", "🪵", FishRarity.JUNK, 12, "Chiếc cốc gỗ nhỏ trôi từ lán trà thượng nguồn.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_WATER_STRIDER", "Bọ gọng vó lướt suối", "🕷️", FishRarity.JUNK, 12, "Vũ công chân dài trượt nhẹ trên mặt nước trong vắt.", ZONE_HSK2, ZONE_NAME_HSK2),

            // COMMON (30%)
            new FishSpec("H2_STREAM_LOACH", "Cá chạch suối", "🐟", FishRarity.COMMON, 26, "Thân thon dài lanh lẹ luồn lách qua các kẽ đá.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_JADE_CRAB", "Cua đá càng xanh", "🦀", FishRarity.COMMON, 28, "Chú cua suối khỏe khoắn nấp dưới tảng đá lớn.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_ROCK_PRAWN", "Tôm càng suối", "🦐", FishRarity.COMMON, 28, "Đôi càng dài ánh xanh sống nơi đầu nguồn.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_SILVER_MULLET", "Cá đối suối bạc", "🐟", FishRarity.COMMON, 27, "Bơi ngược dòng thác nhẹ với lớp vảy ánh bạc.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_RIVER_MUSSEL", "Trai suối ngọc", "🦪", FishRarity.COMMON, 30, "Loài trai nước ngọt vỏ sẫm giấu lớp xà cừ dịu.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_RED_TAIL_CARP", "Cá chép đuôi đỏ", "🐠", FishRarity.COMMON, 32, "Chiếc đuôi đỏ rực uốn lượn duyên dáng giữa dòng.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_NEON_TETRA", "Cá Neon suối ngọc", "🐠", FishRarity.COMMON, 29, "Sọc xanh đỏ phát sáng lấp lánh giữa khe suối râm mát.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_BAMBOO_SHRIMP", "Tôm trúc vân xanh", "🦐", FishRarity.COMMON, 30, "Tôm suối vỏ trong ánh lục, lẩn rất khéo dưới rễ trúc.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_CREEK_PERCH", "Cá vược khe đá", "🐟", FishRarity.COMMON, 31, "Cá vược sọc nâu khỏe mạnh bơi ngược dòng thác nhỏ.", ZONE_HSK2, ZONE_NAME_HSK2),

            // RARE (10%)
            new FishSpec("H2_JADE_TROUT", "Cá hồi suối ngọc", "🐠", FishRarity.RARE, 65, "Loài cá hồi quý ưa dòng nước chảy xiết mát lạnh.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_GOLD_BARBEL", "Cá anh vũ vảy vàng", "🐟", FishRarity.RARE, 70, "Đặc sản quý hiếm vùng thượng nguồn khe đá.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_MOSS_TORTOISE", "Rùa suối mai rêu", "🐢", FishRarity.RARE, 72, "Lớp rêu xanh phủ trên mai giúp cụ ẩn mình rất khéo.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_CRYSTAL_CRAB", "Cua pha lê suối thiêng", "🦀", FishRarity.RARE, 75, "Lớp mai trong suốt lấp lánh như giọt sương rừng.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_GIANT_RIVER_LOBSTER", "Tôm càng xanh khổng lồ", "🦞", FishRarity.RARE, 78, "Tôm càng đại lực với lớp vỏ ngọc bích rực rỡ.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_ANGEL_DISCUS", "Cá dĩa thiên thần", "🐠", FishRarity.RARE, 74, "Thân tròn dẹt sọc ngọc lam uyển chuyển như cánh bướm nước.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_VIOLET_BETTA", "Cá chọi tím suối mây", "🐠", FishRarity.RARE, 76, "Vây dài tím thẫm nổi bật giữa làn sương sớm rừng trúc.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_MOSS_AMMONITE", "Hóa thạch ốc cổ", "🐚", FishRarity.RARE, 72, "Hóa thạch xoắn ốc phủ rêu xanh từ ngàn năm trước.", ZONE_HSK2, ZONE_NAME_HSK2),

            // SUPER_RARE (4.9%)
            new FishSpec("H2_WATERFALL_KOI", "Cá chép vượt thác", "🐉", FishRarity.SUPER_RARE, 175, "Bơi ngược dòng thác dữ — biểu tượng bứt phá HSK 2.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_BAMBOO_SALAMANDER", "Kỳ giông rừng trúc", "🦎", FishRarity.SUPER_RARE, 185, "Sinh vật hiền lành sống ẩn dật cạnh hồ thác bí mật.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_EMERALD_PEARL", "Ngọc Bích Đáy Suối", "💚", FishRarity.SUPER_RARE, 195, "Viên ngọc xanh lục kết tụ từ dòng suối ngàn năm.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_SPIRIT_STURGEON", "Cá tầm thượng nguồn", "🐋", FishRarity.SUPER_RARE, 210, "Loài cá cổ kính hiếm gặp nơi vùng nước sâu nhất.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_SILVER_AROWANA", "Ngân Long thượng nguồn", "🐟", FishRarity.SUPER_RARE, 200, "Vảy bạc lấp lánh như gương nước, tượng trưng cho tài lộc.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_BAMBOO_CROWN_TURTLE", "Kim Quy rừng trúc", "🐢", FishRarity.SUPER_RARE, 205, "Rùa mai vàng lục mang hoa văn trúc cổ linh thiêng.", ZONE_HSK2, ZONE_NAME_HSK2),

            // MYTHIC (0.1%)
            new FishSpec("H2_WATERFALL_SPIRIT_KOI", "Linh Ngư Thác Bạc", "🎏", FishRarity.MYTHIC, 980, "Thần ngư giữ nguồn nước suối rừng, tỏa hào quang ngọc bích.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_JADE_FOREST_DRAGON", "Thanh Long Suối Trúc", "🐲", FishRarity.MYTHIC, 1150, "Rồng nước ẩn mình sau màn sương thác núi thiêng.", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_HOLYY_JADE_SEAL", "Ấn Ngọc Hồ Ly Thượng Nguồn", "🦊", FishRarity.MYTHIC, 1350, "Báu vật ngọc bích khắc linh ấn Holyy của rừng sâu!", ZONE_HSK2, ZONE_NAME_HSK2),
            new FishSpec("H2_MIST_PHOENIX_FISH", "Phượng Ngư Sương Mù", "🕊️", FishRarity.MYTHIC, 1250, "Loài cá thần có đôi vây cánh phượng rực sáng giữa thác mây.", ZONE_HSK2, ZONE_NAME_HSK2),

            // =====================================================================
            // HSK 3 ZONE: Đảo Biển San Hô (36 species)
            // =====================================================================
            // JUNK (55%)
            new FishSpec("H3_KELP_RIBBON", "Rong nho đại dương", "🌿", FishRarity.JUNK, 14, "Chùm rong nho xanh mướt dập dềnh theo sóng biển.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_CORAL_SHARD", "Mảnh san hô trắng", "🪸", FishRarity.JUNK, 14, "Nhánh san hô nhỏ bị sóng đánh dạt vào vịnh.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_STARFISH_MINI", "Sao biển cát", "⭐", FishRarity.JUNK, 14, "Chú sao biển nhỏ nằm phơi nắng trên bãi cát san hô.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_CONCH_EMPTY", "Vỏ ốc tù và", "🐚", FishRarity.JUNK, 14, "Vỏ ốc xoắn áp lên tai nghe tiếng sóng biển vỗ.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_ANCHOR_RUSTY", "Mỏ neo tí hon", "⚓", FishRarity.JUNK, 14, "Chiếc mỏ neo đồ chơi rơi từ con tàu gỗ cổ.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SEA_URCHIN", "Cầu gai nhí", "🫧", FishRarity.JUNK, 14, "Chú nhím biển tròn vo ẩn mình trong hốc đá ngầm.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SHIP_WHEEL", "Bánh lái tàu cổ", "☸️", FishRarity.JUNK, 14, "Bánh lái gỗ bám rong biển trôi dạt từ con tàu thám hiểm xưa.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SUNKEN_BARREL", "Thùng gỗ đắm tàu", "🛢️", FishRarity.JUNK, 14, "Thùng gỗ sồi nẹp sắt nằm yên dưới bãi san hô.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SNORKEL_MASK", "Kính lặn san hô", "🤿", FishRarity.JUNK, 14, "Bộ kính và ống thở của du khách đánh rơi khi ngắm san hô.", ZONE_HSK3, ZONE_NAME_HSK3),

            // COMMON (30%)
            new FishSpec("H3_CLOWNFISH", "Cá hề rạn san hô", "🐠", FishRarity.COMMON, 30, "Chú cá cam sọc trắng tinh nghịch bơi quanh hải quỳ.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_FLYING_FISH", "Cá chuồn lướt sóng", "🐟", FishRarity.COMMON, 32, "Đôi vây rộng giúp cá lướt bay trên mặt biển xanh.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_BLUE_SWIM_CRAB", "Ghẹ xanh đại dương", "🦀", FishRarity.COMMON, 34, "Chú ghẹ càng xanh khỏe khoắn vùng vịnh san hô.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_CORAL_SQUID", "Mực nang rực rỡ", "🦑", FishRarity.COMMON, 35, "Thay đổi sắc màu óng ánh theo từng rạn san hô.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_TROPICAL_PUFFER", "Cá nóc gai tròn", "🐡", FishRarity.COMMON, 36, "Phồng to như quả bóng mỗi khi giật mình mắc câu.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_MACKEREL_SILVER", "Cá thu vịnh xanh", "🐟", FishRarity.COMMON, 38, "Loài cá biển lanh lẹ với những vệt sọc óng ánh.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_BUTTERFLY_FISH", "Cá bướm sọc vàng", "🐠", FishRarity.COMMON, 34, "Thân dẹt vàng trắng kẻ sọc rất dễ nhận ra ở rạn san hô.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_BLUE_TANG", "Cá đuôi gai xanh", "🐟", FishRarity.COMMON, 36, "Xanh coban rực rỡ với chiếc đuôi vàng chanh nổi bật.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_HERMIT_CRAB", "Ốc mượn hồn bãi cát", "🐚", FishRarity.COMMON, 33, "Chú cua nhỏ hay tìm vỏ ốc đẹp để làm ngôi nhà di động.", ZONE_HSK3, ZONE_NAME_HSK3),

            // RARE (10%)
            new FishSpec("H3_OCTOPUS_REEF", "Bạch tuộc thông thái", "🐙", FishRarity.RARE, 78, "Bạch tuộc đỏ khéo léo biết mở nắp lọ mồi.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SEA_TURTLE_AZURE", "Rùa biển vịnh ngọc", "🐢", FishRarity.RARE, 82, "Chú rùa biển hiền hậu lướt nhẹ giữa ánh nắng đại dương.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_RAINBOW_LOBSTER", "Tôm hùm bông san hô", "🦞", FishRarity.RARE, 86, "Chiếc vỏ hoa văn sặc sỡ quý giá từ đảo xa.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_PEARL_OYSTER", "Sò điệp ngọc biếc", "🦪", FishRarity.RARE, 90, "Lớp vỏ sò rực rỡ ấp ủ viên ngọc đại dương.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_BOTTLENOSE_MINI", "Cá heo con thân thiện", "🐬", FishRarity.RARE, 95, "Chú cá heo tinh nghịch nhảy vọt chào đón Holyy.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_DIVING_HELMET", "Mũ thợ lặn đồng cổ", "🪖", FishRarity.RARE, 88, "Mũ lặn bằng đồng nặng trịch, bên trong còn có cá nhỏ trú ngụ.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SWORDFISH_BLUE", "Cá kiếm đại dương", "🐟", FishRarity.RARE, 94, "Mũi kiếm dài sắc bén, lao vút qua mặt biển với tốc độ kinh ngạc.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_LIONFISH_CORAL", "Cá sư tử san hô", "🐠", FishRarity.RARE, 92, "Bộ vây sọc đỏ trắng xòe rộng kiêu hãnh như bờm sư tử.", ZONE_HSK3, ZONE_NAME_HSK3),

            // SUPER_RARE (4.9%)
            new FishSpec("H3_MANTA_RAY", "Cá đuối sao đại dương", "🦈", FishRarity.SUPER_RARE, 210, "Sải cánh uy nghi lướt như bay dưới đáy biển sâu.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_CROWN_JELLYFISH", "Sứa vương miện phát sáng", "🪼", FishRarity.SUPER_RARE, 225, "Tỏa ánh sáng xanh tím huyền ảo giữa vùng biển đêm.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_GOLDEN_SEAHORSE", "Hải mã hoàng kim", "🐉", FishRarity.SUPER_RARE, 240, "Loài hải mã vàng ròng ẩn náu nơi rạn san hô cổ.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SHARK_WHALE", "Cá nhám voi hiền lành", "🐋", FishRarity.SUPER_RARE, 260, "Người khổng lồ hiền hòa mang đốm sao trên lưng.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_GREAT_WHITE_MINI", "Cá mập trắng vịnh sâu", "🦈", FishRarity.SUPER_RARE, 245, "Thợ săn oai vệ với bộ vây lưng sắc lẹm tuần tra vùng biển sâu.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_SUNFISH_OCEAN", "Cá mặt trăng khổng lồ", "🐟", FishRarity.SUPER_RARE, 250, "Loài cá biển kỳ lạ thích phơi mình gần mặt nước đón nắng.", ZONE_HSK3, ZONE_NAME_HSK3),

            // MYTHIC (0.1%)
            new FishSpec("H3_TRIDENT_PEARL", "Minh Châu Hải Thần", "💎", FishRarity.MYTHIC, 1200, "Viên hải châu xanh thẳm phản chiếu ánh sáng ngàn trùng.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_ABYSSAL_LEVIATHAN", "Hải Long Đảo San Hô", "🐲", FishRarity.MYTHIC, 1400, "Thủy long rực rỡ ngự trị vùng biển khơi HSK 3.", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_HOLYY_OCEAN_CROWN", "Vương Miện Hồ Ly Đại Dương", "🦊", FishRarity.MYTHIC, 1600, "Thánh vật tối thượng của đảo san hô mang ấn triện Holyy!", ZONE_HSK3, ZONE_NAME_HSK3),
            new FishSpec("H3_CELESTIAL_UNICORN_SEAHORSE", "Kỳ Lân Hải Mã Tinh Tú", "🦄", FishRarity.MYTHIC, 1550, "Hải mã hồng ngọc mang chiếc sừng kỳ lân tỏa ánh sao biển đêm.", ZONE_HSK3, ZONE_NAME_HSK3),

            // HSK 4 — Rừng Rậm Amazon (25 creatures, 11 decorations)
            new FishSpec("H4_RIVER_PRAWN", "Tôm sông hổ phách", "🦐", FishRarity.JUNK, 16, "Đôi râu dài khẽ rung bên rễ cây ngập nước.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_APPLE_SNAIL", "Ốc táo nâu", "🐌", FishRarity.JUNK, 16, "Chiếc vỏ xoắn màu mật ong nằm dưới một chiếc lá súng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_VICTORIA", "Lá súng khổng lồ", "🍃", FishRarity.JUNK, 16, "Mép lá đỏ dựng lên như vành chiếc thuyền thúng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_DRIFTWOOD", "Gỗ lũa dương xỉ", "🪵", FishRarity.JUNK, 16, "Mầm dương xỉ non bám theo khúc gỗ trôi từ thượng nguồn.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_ACAI", "Chùm quả açaí", "🫐", FishRarity.JUNK, 16, "Chùm quả tím sẫm rụng từ ngọn cọ sau cơn mưa.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_MACAW_FEATHER", "Lông vẹt đuôi dài", "🪶", FishRarity.JUNK, 16, "Một chiếc lông đỏ lam xoay tròn theo dòng nước.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_BRAZIL_NUT", "Quả hạch Brazil", "🌰", FishRarity.JUNK, 16, "Lớp vỏ cứng tách ra, để lộ những hạt màu nâu.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_PADDLE", "Mái chèo gỗ", "🛶", FishRarity.JUNK, 16, "Hai vòng sơn xanh vẫn còn in rõ trên mái chèo cũ.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_BASKET", "Giỏ mây đan", "🧺", FishRarity.JUNK, 16, "Chiếc giỏ thất lạc còn buộc một sợi dây xanh.", ZONE_HSK4, ZONE_NAME_HSK4),

            new FishSpec("H4_PIRANHA", "Cá piranha bụng đỏ", "🐟", FishRarity.COMMON, 38, "Bụng đỏ lóe lên giữa đàn cá bạc khi mặt nước xao động.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_CARDINAL", "Cá neon vua", "🐟", FishRarity.COMMON, 36, "Dải xanh lam và đỏ thắm rực lên dưới bóng lá.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_HATCHETFISH", "Cá búa bạc", "🐟", FishRarity.COMMON, 36, "Chiếc bụng cong như lưỡi rìu lướt sát mặt sông.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_CORY", "Cá chuột đồng", "🐟", FishRarity.COMMON, 37, "Chú cá nhỏ dùng râu dò tìm thức ăn dưới lớp cát.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_ANGELFISH", "Cá thần tiên vằn", "🐠", FishRarity.COMMON, 42, "Cặp vây như hai sợi chỉ đung đưa giữa đám rễ cây.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_DISCUS", "Cá đĩa lam ngọc", "🐠", FishRarity.COMMON, 44, "Những vệt lam uốn lượn trên thân tròn màu cam.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_PUFFER", "Cá nóc Amazon", "🐡", FishRarity.COMMON, 40, "Đốm đen nổi bật trên chiếc bụng vàng tròn xoe.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_OSCAR", "Cá Oscar vân lửa", "🐟", FishRarity.COMMON, 42, "Đốm mắt gần đuôi khiến kẻ săn mồi bối rối.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_PACU", "Cá pacu vây đỏ", "🐟", FishRarity.COMMON, 43, "Một trái chín rơi xuống sông, chú cá liền bơi tới.", ZONE_HSK4, ZONE_NAME_HSK4),

            new FishSpec("H4_PEACOCK_BASS", "Cá hoàng đế đốm đen", "🐠", FishRarity.RARE, 92, "Ba vệt đen trên nền vảy vàng thoắt ẩn giữa những gốc cây.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_KNIFEFISH", "Cá ma đen", "🐟", FishRarity.RARE, 94, "Dải vây bụng dập dờn như một tấm lụa đen.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_REDTAIL", "Cá trê đuôi đỏ", "🐟", FishRarity.RARE, 98, "Đuôi đỏ như than hồng, bộ râu trắng quét nhẹ đáy sông.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_ZEBRA_PLECO", "Cá tỳ bà ngựa vằn", "🐟", FishRarity.RARE, 104, "Những sọc trắng đen nổi bật giữa kẽ đá.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_STINGRAY", "Cá đuối hoa sông", "🐟", FishRarity.RARE, 110, "Đôi cánh tròn điểm hoa nâu lướt êm trên cát.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_RIVER_TURTLE", "Rùa sông đốm vàng", "🐢", FishRarity.RARE, 106, "Đốm vàng bên má lộ ra khi chú rùa ngoi lên đón nắng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_JADE_FROG", "Tượng ếch ngọc", "🐸", FishRarity.RARE, 112, "Đôi mắt vàng của bức tượng nhỏ vẫn sáng dưới lớp bùn.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_COMPASS", "La bàn rừng sâu", "🧭", FishRarity.RARE, 108, "Chiếc kim đỏ vẫn xoay dù đã nằm dưới sông từ lâu.", ZONE_HSK4, ZONE_NAME_HSK4),

            new FishSpec("H4_ARAPAIMA", "Cá hải tượng đỏ", "🐟", FishRarity.SUPER_RARE, 275, "Thân hình khổng lồ với từng lớp vảy viền đỏ như mái ngói.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_ELECTRIC_EEL", "Lươn điện sấm vàng", "⚡", FishRarity.SUPER_RARE, 265, "Tia vàng chạy dọc thân mỗi khi nó uốn mình.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_PINK_DOLPHIN", "Cá heo hồng Amazon", "🐬", FishRarity.SUPER_RARE, 300, "Chiếc mõm dài hồng phấn nhô lên giữa mặt sông phẳng lặng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_BLACK_CAIMAN", "Cá sấu caiman đen", "🐊", FishRarity.SUPER_RARE, 295, "Cặp mắt vàng nhô trên mặt nước trông như hai đốm lửa.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_ANACONDA", "Trăn anaconda xanh", "🐍", FishRarity.SUPER_RARE, 290, "Lớp da đốm tròn hòa lẫn vào những tán lá ven sông.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_MANATEE", "Lợn biển Amazon", "🐾", FishRarity.SUPER_RARE, 280, "Hiền lành gặm cỏ nước dưới những tán cây ngập lũ.", ZONE_HSK4, ZONE_NAME_HSK4),

            new FishSpec("H4_RIVER_KING", "Hải Tượng Vương", "👑", FishRarity.MYTHIC, 1700, "Vương miện lá vàng chỉ hiện lên khi cả khu rừng im tiếng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_MOON_BOTO", "Cá Heo Trăng Tím", "🐬", FishRarity.MYTHIC, 1800, "Tương truyền chiếc sừng vàng dẫn lối cho thuyền lạc dưới trăng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_JAGUAR_MASK", "Mặt Nạ Báo Đốm", "🐆", FishRarity.MYTHIC, 1650, "Mặt nạ vàng nạm ngọc mang ánh mắt của thần rừng.", ZONE_HSK4, ZONE_NAME_HSK4),
            new FishSpec("H4_EMERALD_HEART", "Trái Tim Amazon", "💚", FishRarity.MYTHIC, 1900, "Viên ngọc lục bảo được dây leo vàng ôm trọn, khẽ đập theo nhịp sông.", ZONE_HSK4, ZONE_NAME_HSK4)
    );

    private static final Map<String, FishSpec> BY_CODE;
    private static final Map<String, Map<FishRarity, List<FishSpec>>> BY_ZONE_AND_RARITY;

    static {
        Map<String, FishSpec> byCode = new LinkedHashMap<>();
        Map<String, Map<FishRarity, List<FishSpec>>> byZone = new LinkedHashMap<>();
        for (String zone : List.of(ZONE_HSK1, ZONE_HSK2, ZONE_HSK3, ZONE_HSK4)) {
            Map<FishRarity, List<FishSpec>> byRarity = new EnumMap<>(FishRarity.class);
            for (FishRarity r : FishRarity.values()) {
                byRarity.put(r, new ArrayList<>());
            }
            byZone.put(zone, byRarity);
        }
        for (FishSpec spec : ALL_FISH) {
            byCode.put(spec.code(), spec);
            byZone.get(spec.zoneCode()).get(spec.rarity()).add(spec);
        }
        BY_CODE = Collections.unmodifiableMap(byCode);
        BY_ZONE_AND_RARITY = Collections.unmodifiableMap(byZone);
    }

    public static List<FishSpec> all() {
        return ALL_FISH;
    }

    public static Optional<FishSpec> findByCode(String code) {
        return Optional.ofNullable(BY_CODE.get(code));
    }

    public static String normalizeZone(String raw) {
        if (raw == null) return ZONE_HSK1;
        String upper = raw.trim().toUpperCase(Locale.ROOT);
        if ("HSK2".equals(upper)) {
            return ZONE_HSK2;
        }
        if (ZONE_HSK4.equals(upper)) return ZONE_HSK4;
        if ("HSK3".equals(upper)) {
            return ZONE_HSK3;
        }
        return ZONE_HSK1;
    }

    public static boolean isItem(String fishCode) {
        return fishCode != null && ITEM_CODES.contains(fishCode);
    }

    /** Only creatures have a 1% chance to be Shiny. */
    public static boolean rollShiny(FishSpec spec) {
        return !isItem(spec.code()) && ThreadLocalRandom.current().nextInt(100) == 0;
    }

    public static int shinySellPrice(FishSpec spec) {
        return isItem(spec.code()) ? 0 : spec.sellPrice() * SHINY_SELL_MULTIPLIER;
    }

    public static FishSpec rollRandomFish() {
        return rollRandomFish(ZONE_HSK1, false, false);
    }

    public static FishSpec rollRandomFish(String zoneCode) {
        return rollRandomFish(zoneCode, false, false);
    }

    public static FishSpec rollRandomFish(String zoneCode, boolean usePremiumBait) {
        return rollRandomFish(zoneCode, usePremiumBait, false);
    }

    // Basis points keep 0.15% and 7.35% exact. Divide the remainder in the
    // original 30:55 common-to-junk ratio, assigning any rounding balance to junk.
    static final int ROLL_SIZE = 10_000;

    public record Rates(int junk, int common, int rare, int superRare, int mythic) {
        FishRarity pick(int roll) {
            if (roll < mythic) return FishRarity.MYTHIC;
            if (roll < mythic + superRare) return FishRarity.SUPER_RARE;
            if (roll < mythic + superRare + rare) return FishRarity.RARE;
            if (roll < ROLL_SIZE - junk) return FishRarity.COMMON;
            return FishRarity.JUNK;
        }

        String label(FishRarity rarity) {
            int weight = switch (rarity) {
                case JUNK -> junk;
                case COMMON -> common;
                case RARE -> rare;
                case SUPER_RARE -> superRare;
                case MYTHIC -> mythic;
            };
            return java.math.BigDecimal.valueOf(weight, 2).stripTrailingZeros().toPlainString() + "%";
        }
    }

    public static Rates rates(boolean premium, boolean lucky) {
        int multiplier = lucky ? 3 : 2;
        int rare = (premium ? 1500 : 1000) * multiplier / 2;
        int superRare = (premium ? 700 : 490) * multiplier / 2;
        int mythic = (premium ? 50 : 10) * multiplier / 2;
        int remaining = ROLL_SIZE - rare - superRare - mythic;
        int common = (int) Math.round(remaining * 30.0 / 85);
        return new Rates(remaining - common, common, rare, superRare, mythic);
    }

    public static FishSpec rollRandomFish(String zoneCode, boolean usePremiumBait, boolean luckBuffActive) {
        String zone = normalizeZone(zoneCode);
        Map<FishRarity, List<FishSpec>> zonePools = BY_ZONE_AND_RARITY.getOrDefault(zone, BY_ZONE_AND_RARITY.get(ZONE_HSK1));
        FishRarity rarity = rates(usePremiumBait, luckBuffActive).pick(ThreadLocalRandom.current().nextInt(ROLL_SIZE));
        List<FishSpec> pool = zonePools.get(rarity);
        return pool.get(ThreadLocalRandom.current().nextInt(pool.size()));
    }

    /**
     * Creature length in cm. Decorative items have no length.
     * Be ca nho: 1m (100cm), Be vua: 3m (300cm), Be lon: 5m (500cm).
     */
    public static Integer rollLengthCm(FishSpec spec) {
        if (isItem(spec.code())) return null;
        int minCm;
        int maxCm;
        switch (spec.rarity()) {
            case JUNK -> {
                minCm = 15;
                maxCm = 55;
            }
            case COMMON, RARE, SUPER_RARE, MYTHIC -> {
                minCm = 25;
                maxCm = 360;
            }
            default -> {
                minCm = 20;
                maxCm = 80;
            }
        }
        return ThreadLocalRandom.current().nextInt(minCm, maxCm + 1);
    }
}
