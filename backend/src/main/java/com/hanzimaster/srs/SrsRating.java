package com.hanzimaster.srs;

public enum SrsRating {
    AGAIN(1),
    HARD(2),
    GOOD(3),
    EASY(4);

    private final int code;

    SrsRating(int code) {
        this.code = code;
    }

    public int getCode() {
        return code;
    }

    public static SrsRating fromCode(int code) {
        for (SrsRating r : values()) {
            if (r.code == code) {
                return r;
            }
        }
        throw new IllegalArgumentException("Đánh giá SRS phải từ 1 đến 4 (nhận được: " + code + ")");
    }
}
