-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th4 26, 2026 lúc 09:10 AM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `biznews_db`
--

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `articles`
--

CREATE TABLE `articles` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `summary` text DEFAULT NULL,
  `content` longtext DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `category_id` int(11) DEFAULT NULL,
  `views` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `articles`
--

INSERT INTO `articles` (`id`, `title`, `summary`, `content`, `image`, `category_id`, `views`, `created_at`) VALUES
(1, 'Thị trường chứng khoán tăng mạnh đầu năm 2026', 'Các chuyên gia dự báo kinh tế sẽ có bước đột phá...', 'Đây là nội dung chi tiết của bài viết về kinh tế...', '/img/news-800x500-1.jpg', 1, 150, '2026-04-24 01:55:50'),
(2, 'Đội tuyển bóng đá quốc gia chuẩn bị cho vòng loại World Cup', 'HLV trưởng đã công bố danh sách triệu tập mới nhất...', 'Nội dung chi tiết về thể thao...', '/img/news-800x500-2.jpg', 4, 320, '2026-04-24 01:55:50'),
(3, 'Ra mắt mẫu smartphone màn hình gập thế hệ mới', 'Công nghệ màn hình mới giúp tăng độ bền gấp 2 lần...', 'Nội dung chi tiết về công nghệ...', '/img/news-800x500-3.jpg', 5, 85, '2026-04-24 01:55:50');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `categories`
--

INSERT INTO `categories` (`id`, `name`) VALUES
(1, 'Business'),
(4, 'Sports'),
(5, 'Technologyy'),
(7, 'Pháp Luật');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `comments`
--

CREATE TABLE `comments` (
  `id` int(11) NOT NULL,
  `news_id` int(11) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `content` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `comments`
--

INSERT INTO `comments` (`id`, `news_id`, `email`, `content`, `created_at`) VALUES
(1, 1, 'thanh@gmail.com', 'hay', '2026-04-25 03:12:26'),
(2, 3, 'thanh@gmail.com', 'ok', '2026-04-25 03:45:10'),
(3, 1, 'thanh@gmail.com', 'tuyệt', '2026-04-25 04:42:33'),
(4, 7, '0306241407@caothang.edu.vn', 'vippp', '2026-04-26 07:08:22');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `contacts`
--

CREATE TABLE `contacts` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `message` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `contacts`
--

INSERT INTO `contacts` (`id`, `name`, `email`, `phone`, `subject`, `message`, `created_at`, `status`) VALUES
(1, 'minh thanh', 'thanh@gmail.com', '0855961815', 'bài chatgpt', 'nội dung quá hay', '2026-04-25 04:17:44', 1),
(3, 'Cương Đoàn', 'doancuong671@gmail.com', '0565324868', 'test2', 'hihi', '2026-04-25 12:01:02', 1),
(4, 'Cương Đoàn', 'doancuong671@gmail.com', '0565324868', 'test3', 'hihihi', '2026-04-25 12:11:22', 0);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `news`
--

CREATE TABLE `news` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `summary` text DEFAULT NULL,
  `content` longtext DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `category_id` int(11) DEFAULT NULL,
  `views` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `author` varchar(255) DEFAULT 'Admin',
  `status` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `news`
--

INSERT INTO `news` (`id`, `title`, `summary`, `content`, `image_url`, `category_id`, `views`, `created_at`, `author`, `status`) VALUES
(1, 'Trấn Thành ra mắt phim mới', NULL, 'Kỷ Lục Doanh Thu và Các Mốc Quan Trọng 💰\r\nDựa trên dữ liệu của Box Office Vietnam, đây là các cột mốc doanh thu tiêu biểu của phim Mai:\r\n\r\nTổng Doanh Thu Ghi Nhận: 551,218,084,134 VNĐ (hơn 551 tỷ VNĐ) theo Box Office Vietnam boxofficevietnam.\r\nKỷ Lục Ngày Đầu Công Chiếu: Thu về hơn 25,4 tỷ VNĐ chỉ trong ngày Mùng 1 Tết Nguyên đán (10/02/2024), vượt qua kỷ lục của Nhà bà Nữ (gần 21 tỷ VNĐ ngày Mùng 1 Tết năm trước) baohaiphong.\r\nPhá Mốc 100 Tỷ Nhanh Nhất: Đạt 100 tỷ VNĐ sau 3 ngày và 1 buổi sáng công chiếu, phá vỡ kỷ lục trước đó của Nhà bà Nữ.\r\nPhá Mốc 300 Tỷ Nhanh Nhất: Cán mốc 300 tỷ VNĐ chỉ sau 8 ngày công chiếu, với tốc độ trung bình thu về thêm 37,5 tỷ VNĐ mỗi ngày.\r\nKỷ Lục Doanh Thu Lịch Sử: Đến ngày 01/03/2024, phim chính thức vượt mốc 500 tỷ VNĐ, trở thành phim có doanh thu cao nhất lịch sử phòng vé Việt Nam tại thời điểm đó (sau đó bị phim Mưa đỏ soán ngôi vào năm 2025) tuoitre.\r\nKỷ Lục Vé Bán Trước: Thiết lập kỷ lục phim Việt chiếu Tết có lượng vé đặt trước cao nhất mọi thời đại (hơn 40.000 vé trước ngày công chiếu)..', '/img/news-700x435-1.jpg', 1, 1513, '2026-04-24 11:20:45', 'Admin', 1),
(2, 'Thị trường chuyển nhượng 2026', NULL, 'Tiền đạo người Pháp Kylian Mbappe đã làm rung chuyển gã khổng lồ bóng đá Pháp khi anh gửi lá thư cho lãnh đạo PSG tuyên bố không kích hoạt điều khoản gia hạn hợp đồng thêm 1 năm với CLB. Điều đó đồng nghĩa Mbappe sẽ trở thành cầu thủ tự do vào mùa hè năm 2024.\r\n\r\nMbappe nói rõ sẽ không gia hạn hợp đồng với PSG. ẢNH: EPA\r\nMbappe nói rõ sẽ không gia hạn hợp đồng với PSG. ẢNH: EPA\r\n\r\nHợp đồng hiện tại giữa Mbappe với PSG có giá trị 900.000 bảng Anh/tuần và hết hạn vào tháng 6-2024. PSG không sẵn sàng để mất trắng Mbappe, vì vậy, một vụ chuyển nhượng bom tấn có khả năng xảy ra vào mùa hè này.\r\n\r\nReal Madrid từ lâu đã được cho là điểm đến tiếp theo của Kylian Mbappe, khi Carlo Ancelotti đã bỏ lỡ cơ hội chiêu mộ anh vào năm 2022. Tuy nhiên, các báo cáo ở Tây Ban Nha cho rằng Mbappe có thể sẽ đến Man United.', '/img/news-700x435-2.jpg', 5, 904, '2026-04-24 11:20:45', 'Admin', 1),
(3, 'Công nghệ AI bùng nổ', NULL, 'ChatGPT-5 là gì và khi nào ra mắt?\r\n\r\nOpenAI đã chính thức ra mắt GPT‑5 vào ngày 7–8/8/2025, nâng cấp đáng kể từ phiên bản GPT‑4o trước đây. Đây là mô hình AI hàng đầu hiện nay, được đánh giá có năng lực như một \"trợ lý tiến sĩ\", với khả năng xử lý đa tác vụ thông minh hơn.\r\n\r\nNhững cải tiến nổi bật của GPT-5\r\n\r\nKhả năng suy luận sâu & logic nâng cao: Tự động “biết khi nào cần trả lời nhanh, khi nào cần suy nghĩ kỹ hơn” nhờ hệ thống điều phối linh hoạt.\r\nĐa phương thức & ngữ cảnh dài: Hỗ trợ nhập – xuất đa dạng (text, hình, âm thanh, video), mở rộng ngữ cảnh đến hàng trăm nghìn tokens.\r\nRa lệnh bằng voice và cá nhân hóa tương tác: Giới thiệu tính năng “ChatGPT Voice” mới mượt mà và các kiểu cá tính tùy chọn (cynic, robot, nerd…).\r\nCode tốt hơn, ít sai sót hơn: Cải thiện lớn trong lập trình, tạo ứng dụng từ lệnh đơn giản, giảm \"hallucination\" (thông tin sai) The Times of India.\r\nMiễn phí & giới hạn sử dụng\r\n\r\nGPT‑5 hiện khả dụng cho mọi người dùng ChatGPT, kể cả miễn phí. Tuy nhiên, bản miễn phí có giới hạn về lượt sử dụng và sẽ tự động chuyển sang phiên bản “mini” khi đạt giới hạn.', '/img/news-700x435-3.jpg', 4, 2008, '2026-04-24 11:20:45', 'Admin', 1),
(4, 'Hội nghị kinh tế G7', 'Thảo luận về lạm phát toàn cầu', '– Một số cơ hội:\n\n+ Quá trình toàn cầu hóa kinh tế không những mở rộng thị trường ra nước ngoài, mà còn mở rộng thị trường trong nước do nền kinh tế có cơ hội phát triển mạnh mẽ.\n\n+ Bằng việc chuyên môn hoá sản xuất và xuất khẩu sản phẩm mà nước đó có lợi thế so sánh, tổng sản lượng về sản phẩm trên thế giới sẽ tăng lên, kết quả là mỗi nước đều có lợi ích từ thương mại. Như vậy, lợi thế so sánh là cơ sở để các nước giao thương với nhau và là cơ sở để thực hiện phân công lao động quốc tế.\n\n+ Trong điều kiện toàn cầu hóa, nền kinh tế sản xuất phát triển theo tiến trình chuyên môn hoá mang tính quốc tế, điều này làm cho thị trường tiêu thụ rộng lớn hơn, sản xuất nhiều hơn dẫn đến quy mô sản xuất ngày càng mở rộng, làm cho sự chuyển dịch lao động quốc tế diễn ra một cách mạnh mẽ, đặc biệt là cơ hội cho lao động các nước trong khu vực.\n\n+ Toàn cầu hoá trong phạm vi kinh tế, thực tế đã thấy các dòng chảy tư bản ở quy mô toàn cầu, kéo theo các dòng chảy về thương mại, kỹ thuật, công nghệ, thông tin và văn hóa. Các khía cạnh kinh tế của toàn cầu hóa dẫn đến sự phát triển của một thị trường thế giới, nơi các nhà sản xuất, các quốc gia có thể cạnh tranh, bằng cách đảm bảo dòng chảy về vốn, công nghệ…', '/img/news-700x435-4.jpg', 4, 751, '2026-04-24 11:20:45', 'Admin', 1),
(5, 'Trấn Thành ra mắt phim mới', NULL, 'Kỷ Lục Doanh Thu và Các Mốc Quan Trọng 💰\r\nDựa trên dữ liệu của Box Office Vietnam, đây là các cột mốc doanh thu tiêu biểu của phim Mai:\r\n\r\nTổng Doanh Thu Ghi Nhận: 551,218,084,134 VNĐ (hơn 551 tỷ VNĐ) theo Box Office Vietnam boxofficevietnam.\r\nKỷ Lục Ngày Đầu Công Chiếu: Thu về hơn 25,4 tỷ VNĐ chỉ trong ngày Mùng 1 Tết Nguyên đán (10/02/2024), vượt qua kỷ lục của Nhà bà Nữ (gần 21 tỷ VNĐ ngày Mùng 1 Tết năm trước) baohaiphong.\r\nPhá Mốc 100 Tỷ Nhanh Nhất: Đạt 100 tỷ VNĐ sau 3 ngày và 1 buổi sáng công chiếu, phá vỡ kỷ lục trước đó của Nhà bà Nữ.\r\nPhá Mốc 300 Tỷ Nhanh Nhất: Cán mốc 300 tỷ VNĐ chỉ sau 8 ngày công chiếu, với tốc độ trung bình thu về thêm 37,5 tỷ VNĐ mỗi ngày.\r\nKỷ Lục Doanh Thu Lịch Sử: Đến ngày 01/03/2024, phim chính thức vượt mốc 500 tỷ VNĐ, trở thành phim có doanh thu cao nhất lịch sử phòng vé Việt Nam tại thời điểm đó (sau đó bị phim Mưa đỏ soán ngôi vào năm 2025) tuoitre.\r\nKỷ Lục Vé Bán Trước: Thiết lập kỷ lục phim Việt chiếu Tết có lượng vé đặt trước cao nhất mọi thời đại (hơn 40.000 vé trước ngày công chiếu)..', '/img/news-700x435-1.jpg', 1, 1508, '2026-04-24 11:20:45', 'Admin', 1),
(7, 'Tổng Bí thư, Chủ tịch nước Tô Lâm dâng hương tri ân các Vua Hùng tại Phú Thọ', NULL, 'Sáng 26/4 (tức mùng 10/3 năm Bính Ngọ), tại Khu di tích lịch sử Quốc gia Đặc biệt Đền Hùng (tỉnh Phú Thọ), Tổng Bí thư, Chủ tịch nước Tô Lâm cùng đoàn lãnh đạo, nguyên lãnh đạo Đảng, Nhà nước đã thành kính dâng hương tưởng niệm các Vua Hùng, tri ân công lao dựng nước của Tổ tiên.\r\nChủ Nhật 26/04/2026 09:30 (GMT+7)\r\nĐúng 7h, đoàn khởi hành từ sân Trung tâm lễ hội, di chuyển qua cổng đền lên Đền Thượng.\r\n\r\nTrong không khí trang nghiêm của ngày Giỗ Tổ Hùng Vương, nghi lễ dâng hương được tổ chức trọng thể với sự tham dự của nhiều lãnh đạo, nguyên lãnh đạo Đảng, Nhà nước, đại diện các ban, bộ, ngành Trung ương và địa phương, cùng đông đảo đồng bào, kiều bào từ muôn nơi tề tựu.', '/img/tin-hot-1.jpg', 7, 3, '2026-04-26 07:07:18', 'admin', 1);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `subscribers`
--

CREATE TABLE `subscribers` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Đang đổ dữ liệu cho bảng `subscribers`
--

INSERT INTO `subscribers` (`id`, `email`, `created_at`) VALUES
(1, '0306241407@caothang.edu.vn', '2026-04-24 03:03:44'),
(2, '0306241408@caothang.edu.vn', '2026-04-24 03:05:45'),
(3, '0306241409@caothang.edu.vn', '2026-04-24 10:07:52'),
(6, '03062414010@caothang.edu.vn', '2026-04-24 10:08:18'),
(8, '030624111@caothang.edu.vn', '2026-04-24 10:32:50'),
(9, '0306241410@caothang.edu.vn', '2026-04-24 11:02:21'),
(10, '0902341467@gmail.com', '2026-04-25 02:33:43'),
(11, 'thanh@gmail.com', '2026-04-25 03:10:31'),
(13, 'admin@gmail.com', '2026-04-25 04:42:18');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) DEFAULT NULL,
  `password` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `users`
--

INSERT INTO `users` (`id`, `username`, `password`) VALUES
(1, 'admin', '234567aA');

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `articles`
--
ALTER TABLE `articles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category_id` (`category_id`);

--
-- Chỉ mục cho bảng `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`);

--
-- Chỉ mục cho bảng `comments`
--
ALTER TABLE `comments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `news_id` (`news_id`);

--
-- Chỉ mục cho bảng `contacts`
--
ALTER TABLE `contacts`
  ADD PRIMARY KEY (`id`);

--
-- Chỉ mục cho bảng `news`
--
ALTER TABLE `news`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category_id` (`category_id`);

--
-- Chỉ mục cho bảng `subscribers`
--
ALTER TABLE `subscribers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email_unique` (`email`);

--
-- Chỉ mục cho bảng `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `articles`
--
ALTER TABLE `articles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT cho bảng `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT cho bảng `comments`
--
ALTER TABLE `comments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `contacts`
--
ALTER TABLE `contacts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT cho bảng `news`
--
ALTER TABLE `news`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT cho bảng `subscribers`
--
ALTER TABLE `subscribers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT cho bảng `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `articles`
--
ALTER TABLE `articles`
  ADD CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`);

--
-- Các ràng buộc cho bảng `comments`
--
ALTER TABLE `comments`
  ADD CONSTRAINT `comments_ibfk_1` FOREIGN KEY (`news_id`) REFERENCES `news` (`id`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `news`
--
ALTER TABLE `news`
  ADD CONSTRAINT `news_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
