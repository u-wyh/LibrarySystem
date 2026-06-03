/**
 * 作用：二维码生成工具，基于 Google ZXing。
 * 用法：QRCodeUtil.toBase64(content, 200, 200) 返回 data:image/png;base64,... 字符串。
 */
package com.library.util;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.MultiFormatWriter;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;

import java.io.ByteArrayOutputStream;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

public class QRCodeUtil {

    /**
     * 生成 PNG 格式二维码的 Base64 data URI。
     *
     * @param content 二维码内容（读者编号 / 图书编号等）
     * @param width   像素宽
     * @param height  像素高
     */
    public static String toBase64(String content, int width, int height) {
        if (content == null || content.isEmpty()) {
            return "";
        }
        try {
            Map<EncodeHintType, Object> hints = new HashMap<>();
            hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
            hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.M);
            hints.put(EncodeHintType.MARGIN, 1);

            BitMatrix matrix = new MultiFormatWriter().encode(content, BarcodeFormat.QR_CODE, width, height, hints);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            MatrixToImageWriter.writeToStream(matrix, "PNG", out);
            byte[] bytes = out.toByteArray();
            return "data:image/png;base64," + Base64.getEncoder().encodeToString(bytes);
        } catch (Exception e) {
            return "";
        }
    }

    public static String toBase64(String content) {
        return toBase64(content, 220, 220);
    }
}
