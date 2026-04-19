<%-- 作用：读者首页，集中展示借阅入口和个人常用功能导航。 --%>
</html>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <html>

    <head>
        <title>${readercard.name}的主页</title>
        <link rel="stylesheet" href="css/bootstrap.min.css">
        <script src="js/jquery-3.2.1.js"></script>
        <script src="js/bootstrap.min.js"></script>
        <script>
            $(function () {
                $('#header').load('reader_header.html');
            })
        </script>
    </head>

    <body background="static/img/ben_tu.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

        <style>
            .glass-card {
                position: fixed;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                width: 650px;
                padding: 50px;
                background: rgba(255, 255, 255, 0.2);
                backdrop-filter: blur(12px);
                -webkit-backdrop-filter: blur(12px);
                border: 1px solid rgba(255, 255, 255, 0.4);
                border-radius: 16px;
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
                text-align: center;
                animation: fadeInUp 0.8s ease-out;
            }

            .glass-card-content {
                color: #ffffff;
            }

            .glass-card-title {
                font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
                font-size: 42px;
                font-weight: 600;
                margin-bottom: 16px;
                text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
            }

            .glass-card-subtitle {
                font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
                font-size: 24px;
                color: rgba(255, 255, 255, 0.9);
                margin-bottom: 32px;
                font-weight: 400;
            }

            .glass-card-description {
                font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
                font-size: 18px;
                line-height: 1.8;
                color: rgba(255, 255, 255, 0.85);
                margin: 0;
                text-align: justify;
            }

            @keyframes fadeInUp {
                from {
                    opacity: 0;
                    transform: translate(-50%, -40%);
                }

                to {
                    opacity: 1;
                    transform: translate(-50%, -50%);
                }
            }
        </style>
        <div id="header"></div>

        <div class="glass-card">
            <div class="glass-card-content">
                <h1 class="glass-card-title">上海大学图书管理系统</h1>
                <p class="glass-card-subtitle">智能·高效·便捷</p>
                <p class="glass-card-description">
                    本系统提供全面的图书管理功能，包括图书查询、借阅管理、读者管理等。
                    旨在为师生提供便捷的图书服务，提升图书馆管理效率。
                </p>
            </div>
        </div>

    </body>

    </html>