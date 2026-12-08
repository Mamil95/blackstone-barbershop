package com.blackstone.barbershop.services;

/**
 * Utilitas untuk menormalkan nomor telepon Indonesia sebelum disimpan/dicari di database.
 *
 * Pengguna dapat mengetik "0811876543", "+62 811-9876-543", atau "628119876543".
 * seluruhnya harus dapat menemukan akun yang sama sehingga login tidak gagal
 * karena format nomor yang berbeda.
 */
public final class PhoneNumberNormalizer {

    private PhoneNumberNormalizer() {
    }

    /**
     * Mengembalikan nomor dalam format kanonik {@code +62xxxxxxxxx}.
     * Mengembalikan string kosong bila input tidak memuat digit yang valid.
     */
    public static String normalize(String rawPhoneNumber) {
        if (rawPhoneNumber == null) {
            return "";
        }

        // Buang semua karakter selain digit.
        StringBuilder digits = new StringBuilder();
        for (char character : rawPhoneNumber.toCharArray()) {
            if (Character.isDigit(character)) {
                digits.append(character);
            }
        }

        if (digits.isEmpty()) {
            return "";
        }

        String number = digits.toString();

        // Buang satu atau beberapa nol di depan (mis. 00062811...).
        int firstSignificantIndex = 0;
        while (firstSignificantIndex < number.length() - 1 && number.charAt(firstSignificantIndex) == '0') {
            firstSignificantIndex++;
        }
        number = number.substring(firstSignificantIndex);

        if (number.startsWith("62")) {
            return "+" + number;
        }
        if (number.startsWith("8")) {
            return "+62" + number;
        }
        if (number.startsWith("0")) {
            return "+62" + number.substring(1);
        }
        return number;
    }

    /**
     * Mengembalikan daftar kandidat nomor yang mungkin tersimpan di database,
     * diurutkan dari kandidat paling mungkin sampai paling umum digunakan.
     */
    public static String[] lookupCandidates(String rawPhoneNumber) {
        String trimmed = rawPhoneNumber == null ? "" : rawPhoneNumber.trim();
        String normalized = normalize(trimmed);

        if (normalized.isEmpty()) {
            return trimmed.isEmpty() ? new String[0] : new String[]{trimmed};
        }
        if (trimmed.equals(normalized)) {
            return new String[]{normalized};
        }
        return new String[]{normalized, trimmed};
    }
}