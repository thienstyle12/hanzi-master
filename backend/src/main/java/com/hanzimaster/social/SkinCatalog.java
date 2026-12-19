package com.hanzimaster.social;

import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

public final class SkinCatalog {

    private SkinCatalog() {
    }

    public enum SkinRarity {
        D("Hạng D · Phổ thông", "#F8FAFC", 500, 15, 1),
        C("Hạng C · Khá hiếm", "#22C55E", 300, 30, 2),
        B("Hạng B · Hiếm", "#3B82F6", 150, 60, 3),
        A("Hạng A · Sử thi", "#A855F7", 45, 150, 4),
        S("Hạng S · Huyền thoại", "#EF4444", 5, 400, 5);

        private final String labelVi;
        private final String borderColorHex;
        private final int weightPermille;
        private final int duplicateBonusCoins;
        private final int tierRank;

        SkinRarity(String labelVi, String borderColorHex, int weightPermille, int duplicateBonusCoins, int tierRank) {
            this.labelVi = labelVi;
            this.borderColorHex = borderColorHex;
            this.weightPermille = weightPermille;
            this.duplicateBonusCoins = duplicateBonusCoins;
            this.tierRank = tierRank;
        }

        public String getLabelVi() {
            return labelVi;
        }

        public String getBorderColorHex() {
            return borderColorHex;
        }

        public int getWeightPermille() {
            return weightPermille;
        }

        public int getDuplicateBonusCoins() {
            return duplicateBonusCoins;
        }

        public int getTierRank() {
            return tierRank;
        }
    }

    public record SkinSpec(
            String code,
            String nameVi,
            SkinRarity rarity,
            String imageUrl
    ) {
    }

    private static final List<SkinSpec> ALL_SKINS = List.of(
            // D — White (50%)
            new SkinSpec("HOLYY_CUNG_THU", "Holyy Cung Thủ", SkinRarity.D, "/skins/cung-thu.webp"),

            // C — Green (30%)
            new SkinSpec("HOLYY_MOT_SACH", "Holyy Mọt Sách", SkinRarity.C, "/skins/mot-sach.webp"),
            new SkinSpec("HOLYY_NHA_THAM_HIEM", "Holyy Nhà Thám Hiểm", SkinRarity.C, "/skins/nha-tham-hiem.webp"),

            // B — Blue (15%)
            new SkinSpec("HOLYY_DU_HANH_THOI_GIAN", "Holyy Du Hành Thời Gian", SkinRarity.B, "/skins/du-hanh-thoi-gian.webp"),
            new SkinSpec("HOLYY_TRUNG_THU", "Holyy Lễ Hội Trung Thu", SkinRarity.B, "/skins/le-hoi-trung-thu.webp"),
            new SkinSpec("HOLYY_MUA_HE", "Holyy Mùa Hè", SkinRarity.B, "/skins/mua-he.webp"),
            new SkinSpec("HOLYY_PHI_HANH_GIA", "Holyy Phi Hành Gia", SkinRarity.B, "/skins/phi-hanh-gia.webp"),
            new SkinSpec("HOLYY_THU_AM_AP", "Holyy Thu Ấm Áp", SkinRarity.B, "/skins/thu-am-ap.webp"),

            // A — Purple (4.5%)
            new SkinSpec("HOLYY_CHIEM_TINH", "Holyy Chiêm Tinh Pháp Sư", SkinRarity.A, "/skins/chiem-tinh-phap-su.webp"),
            new SkinSpec("HOLYY_DAU_NGAO_NGO", "Holyy Dâu Ngáo Ngơ", SkinRarity.A, "/skins/dau-ngao-ngo.webp"),
            new SkinSpec("HOLYY_GIANG_SINH", "Holyy Giáng Sinh An Lành", SkinRarity.A, "/skins/giang-sinh-an-lanh.webp"),
            new SkinSpec("HOLYY_HALLOWEEN", "Holyy Halloween", SkinRarity.A, "/skins/halloween.webp"),
            new SkinSpec("HOLYY_CHOI_TET", "Holyy Chơi Tết", SkinRarity.A, "/skins/holyy-choi-tet.webp"),
            new SkinSpec("HOLYY_MAT_PHUONG_HUONG", "Holyy Mất Phương Hướng", SkinRarity.A, "/skins/mat-phuong-huong.webp"),
            new SkinSpec("HOLYY_NGOC_HOANG", "Holyy Ngọc Hoàng Đại Đế", SkinRarity.A, "/skins/ngoc-hoang-dai-de.webp"),
            new SkinSpec("HOLYY_PHONG_THU", "Holyy Phòng Thủ Tuyệt Đối", SkinRarity.A, "/skins/phong-thu-tuyet-doi.webp"),

            // S — Red (0.5%)
            new SkinSpec("HOLYY_BUON_CUA_ANH", "Holyy Buồn Của Anh", SkinRarity.S, "/skins/buon-cua-anh.webp"),
            new SkinSpec("HOLYY_EM_BE_LAN", "Holyy Em Bé Lân", SkinRarity.S, "/skins/em-be-lan.webp"),
            new SkinSpec("HOLYY_ANH_DAO", "Holyy Lễ Hội Anh Đào", SkinRarity.S, "/skins/le-hoi-anh-dao.webp"),
            new SkinSpec("HOLYY_DUA_HAU", "Holyy Một Bụng Dưa Hấu", SkinRarity.S, "/skins/mot-bung-dua-hau.webp")
    );

    private static final Map<String, SkinSpec> BY_CODE;
    private static final Map<SkinRarity, List<SkinSpec>> BY_RARITY;

    static {
        Map<String, SkinSpec> byCode = new LinkedHashMap<>();
        Map<SkinRarity, List<SkinSpec>> byRarity = new EnumMap<>(SkinRarity.class);
        for (SkinRarity r : SkinRarity.values()) {
            byRarity.put(r, new ArrayList<>());
        }
        for (SkinSpec spec : ALL_SKINS) {
            byCode.put(spec.code(), spec);
            byRarity.get(spec.rarity()).add(spec);
        }
        BY_CODE = Collections.unmodifiableMap(byCode);
        BY_RARITY = Collections.unmodifiableMap(byRarity);
    }

    public static List<SkinSpec> all() {
        return ALL_SKINS;
    }

    public static Optional<SkinSpec> findByCode(String code) {
        if (code == null || code.isBlank()) {
            return Optional.empty();
        }
        return Optional.ofNullable(BY_CODE.get(code.trim()));
    }

    /**
     * Roll theo dung ti le CS:GO:
     * 0..4     -> S (0.5%)
     * 5..49    -> A (4.5%)
     * 50..199  -> B (15%)
     * 200..499 -> C (30%)
     * 500..999 -> D (50%)
     */
    public static SkinSpec rollRandomSkin() {
        int roll = ThreadLocalRandom.current().nextInt(1000);
        SkinRarity rarity;
        if (roll < 5) {
            rarity = SkinRarity.S;
        } else if (roll < 50) {
            rarity = SkinRarity.A;
        } else if (roll < 200) {
            rarity = SkinRarity.B;
        } else if (roll < 500) {
            rarity = SkinRarity.C;
        } else {
            rarity = SkinRarity.D;
        }
        List<SkinSpec> pool = BY_RARITY.get(rarity);
        return pool.get(ThreadLocalRandom.current().nextInt(pool.size()));
    }
}
