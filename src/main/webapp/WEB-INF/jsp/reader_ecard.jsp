<%-- 作用：电子阅览证（仿实体卡 + 二维码）。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>电子阅览证</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body { background: linear-gradient(135deg, #1e3c72, #2a5298); padding-top: 100px; min-height: 100vh; }
        .ecard {
            max-width: 460px; margin: 0 auto; padding: 30px;
            background: linear-gradient(135deg, #f7971e, #ffd200);
            border-radius: 20px; color: #333;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
            position: relative;
        }
        .ecard-title { font-size: 22px; font-weight: bold; letter-spacing: 2px; }
        .ecard-sub { font-size: 12px; opacity: 0.7; letter-spacing: 1px; }
        .ecard-info { margin-top: 20px; line-height: 2; font-size: 15px; }
        .ecard-info strong { display: inline-block; min-width: 80px; }
        .ecard-qr { background: white; padding: 12px; border-radius: 8px;
            display: inline-block; margin-top: 16px; }
        .ecard-qr img { width: 180px; height: 180px; display:block; }
        .ecard-footer { font-size: 11px; opacity: 0.6; text-align: right; margin-top: 10px; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="ecard">
    <div class="ecard-title">上海大学图书馆</div>
    <div class="ecard-sub">SHU LIBRARY · E-CARD</div>
    <hr>
    <div class="ecard-info">
        <strong>姓名：</strong>${reader.name}<br>
        <strong>学号：</strong>${reader.readerNo}<br>
        <strong>类型：</strong>${reader.readerType}<br>
        <strong>编号：</strong>${readerCard.readerId}<br>
        <strong>性别：</strong>${reader.sex}<br>
        <strong>有效期：</strong>长期有效
    </div>
    <div style="text-align:center;">
        <div class="ecard-qr">
            <img src="${qrBase64}" alt="二维码">
        </div>
    </div>
    <div class="ecard-footer">此证件仅供本人使用，请妥善保管</div>
</div>
</body>
</html>
