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
            String loreVi
    ) {
    }

    public static final int BAIT_PRICE = 10;

    private static final List<FishSpec> ALL_FISH = List.of(
            // JUNK (55%) - Sell price equals 10 Xu bait price!
            new FishSpec("SEAWEED", "Rong biển xanh", "🌿", FishRarity.JUNK, 10, "Một bó rong hồ mềm mại quấn vào lưỡi câu."),
            new FishSpec("EMPTY_SHELL", "Vỏ sò rỗng", "🐚", FishRarity.JUNK, 10, "Vỏ sò trắng phát ra tiếng sóng hồ rì rào."),
            new FishSpec("OLD_SANDAL", "Dép rơm cổ", "🩴", FishRarity.JUNK, 10, "Chiếc dép thất lạc dưới đáy hồ tự bao giờ."),
            new FishSpec("MUD_SNAIL", "Ốc bùn nhỏ", "🐌", FishRarity.JUNK, 10, "Chú ốc nhỏ chậm rãi bám lên phao câu."),
            new FishSpec("GOBY_FISH", "Cá bống nhí", "🐟", FishRarity.JUNK, 10, "Chú cá bống bé xíu hay đi lạc vào ổ mồi."),
            new FishSpec("GRASS_SHRIMP", "Tép đồng", "🦐", FishRarity.JUNK, 10, "Chú tép nhỏ trong suốt nhảy tanh tách."),

            // COMMON (30%)
            new FishSpec("RIVER_CARP", "Cá chép bạc", "🐟", FishRarity.COMMON, 22, "Cá chép khỏe khoắn vảy bạc lấp lánh dưới nắng chiều."),
            new FishSpec("TIGER_PRAWN", "Tôm sú vằn", "🦐", FishRarity.COMMON, 24, "Tôm sú tươi rói với những đường vằn đen rõ nét."),
            new FishSpec("FIELD_CRAB", "Cua đồng càng đỏ", "🦀", FishRarity.COMMON, 25, "Chú cua đồng khỏe khoắn giơ đôi càng kẹp mồi."),
            new FishSpec("WHITE_CLAM", "Nghêu trắng", "🦪", FishRarity.COMMON, 22, "Con nghêu mập mạp nằm im dưới lớp cát mịn."),
            new FishSpec("SQUID_MINI", "Mực ống non", "🦑", FishRarity.COMMON, 26, "Chú mực ống phun nhẹ bọt nước khi lên bờ."),
            new FishSpec("TILAPIA", "Cá rô phi vàng", "🐠", FishRarity.COMMON, 24, "Cá rô phi thân tròn béo múp quen thuộc."),

            // RARE (10%)
            new FishSpec("KOI_LOTUS", "Cá Koi Liên Hoa", "🐠", FishRarity.RARE, 55, "Cá Koi đỏ trắng tượng trưng cho sự kiên trì học tập."),
            new FishSpec("BLUE_CRAYFISH", "Tôm hùm đất xanh", "🦞", FishRarity.RARE, 60, "Lớp vỏ xanh lam hiếm gặp ánh lên sắc ngọc."),
            new FishSpec("KING_CRAB_MINI", "Cua hoàng đế nhỏ", "🦀", FishRarity.RARE, 65, "Chiến lợi phẩm quý giá từ vùng nước sâu."),
            new FishSpec("JADE_ABALONE", "Bào ngư ngọc", "🐚", FishRarity.RARE, 58, "Lớp xà cừ bên trong óng ánh bảy sắc cầu vồng."),
            new FishSpec("GOLD_SEAHORSE", "Cá ngựa vàng", "🐡", FishRarity.RARE, 62, "Sinh vật nhỏ duyên dáng hiếm khi lộ diện."),

            // SUPER_RARE (4.9%)
            new FishSpec("MOON_PEARL", "Ngọc trai ánh trăng", "🫧", FishRarity.SUPER_RARE, 150, "Viên ngọc trai tự nhiên tỏa sáng dịu mắt trong đêm."),
            new FishSpec("DRAGON_CARP", "Cá chép hóa rồng", "🐉", FishRarity.SUPER_RARE, 165, "Vảy vàng rực rỡ — biểu tượng vượt vũ môn thành công."),
            new FishSpec("JADE_TURTLE", "Rùa ngọc bích", "🐢", FishRarity.SUPER_RARE, 160, "Cụ rùa mai ngọc mang lại may mắn trường thọ."),
            new FishSpec("PHOENIX_LOBSTER", "Tôm hùm phượng hoàng", "🦞", FishRarity.SUPER_RARE, 180, "Sắc đỏ cam rực như ngọn lửa của Holyy."),

            // MYTHIC (0.1%)
            new FishSpec("NINE_TAIL_ORB", "Long Châu Cửu Vĩ", "🔮", FishRarity.MYTHIC, 888, "Bảo vật truyền thuyết kết tinh linh khí hồ thiêng suốt nghìn năm."),
            new FishSpec("ANCIENT_LEVIATHAN", "Thủy Long Cổ Đại", "🐲", FishRarity.MYTHIC, 999, "Thần thú trấn giữ đáy hồ sâu, chỉ người cực kỳ tinh thông mới câu được."),
            new FishSpec("HOLYY_PEARL", "Ngọc Trai Hồ Ly Huyền Thoại", "🦊", FishRarity.MYTHIC, 1200, "Báu vật tối thượng mang ấn triện hồ ly Holyy phát sáng rực rỡ!")
    );

    private static final Map<String, FishSpec> BY_CODE;
    private static final Map<FishRarity, List<FishSpec>> BY_RARITY;

    static {
        Map<String, FishSpec> byCode = new LinkedHashMap<>();
        Map<FishRarity, List<FishSpec>> byRarity = new EnumMap<>(FishRarity.class);
        for (FishRarity r : FishRarity.values()) {
            byRarity.put(r, new ArrayList<>());
        }
        for (FishSpec spec : ALL_FISH) {
            byCode.put(spec.code(), spec);
            byRarity.get(spec.rarity()).add(spec);
        }
        BY_CODE = Collections.unmodifiableMap(byCode);
        BY_RARITY = Collections.unmodifiableMap(byRarity);
    }

    public static List<FishSpec> all() {
        return ALL_FISH;
    }

    public static Optional<FishSpec> findByCode(String code) {
        return Optional.ofNullable(BY_CODE.get(code));
    }

    /**
     * Exact probability roll out of 1000:
     * 0       -> MYTHIC (0.1%)
     * 1..49   -> SUPER_RARE (4.9%)
     * 50..149 -> RARE (10.0%)
     * 150..449-> COMMON (30.0%)
     * 450..999-> JUNK (55.0%)
     */
    public static FishSpec rollRandomFish() {
        int roll = ThreadLocalRandom.current().nextInt(1000);
        FishRarity rarity;
        if (roll == 0) {
            rarity = FishRarity.MYTHIC;
        } else if (roll < 50) {
            rarity = FishRarity.SUPER_RARE;
        } else if (roll < 150) {
            rarity = FishRarity.RARE;
        } else if (roll < 450) {
            rarity = FishRarity.COMMON;
        } else {
            rarity = FishRarity.JUNK;
        }
        List<FishSpec> pool = BY_RARITY.get(rarity);
        return pool.get(ThreadLocalRandom.current().nextInt(pool.size()));
    }
}
