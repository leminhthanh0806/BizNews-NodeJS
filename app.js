const express = require('express');
const path = require('path');
const session = require('express-session'); // Thư viện để quản lý đăng nhập
const app = express();

// 1. CẤU HÌNH VIEW ENGINE
app.set('views', path.join(__dirname, 'views'));
app.set('view engine', 'ejs');

// 2. CẤU HÌNH SESSION (Phải đặt TRƯỚC các Router)
// Đây là chìa khóa để fix lỗi trang trắng khi gán req.session.adminId
app.use(session({
    secret: 'bi_mat_biznews_2026', // Chuỗi ký tự bất kỳ để mã hóa session
    resave: false,
    saveUninitialized: true,
    cookie: { 
        secure: false, // Để false vì chạy trên localhost (http)
        maxAge: 24 * 60 * 60 * 1000 // Session tồn tại trong 1 ngày
    }
}));

// 3. CẤU HÌNH ĐỌC DỮ LIỆU TỪ FORM (BODY-PARSER)
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 4. CẤU HÌNH THƯ MỤC PUBLIC (CSS, IMG, JS)
app.use(express.static(path.join(__dirname, 'public'))); 

// 5. KẾT NỐI ROUTER
const webRoutes = require('./src/routes/web');
app.use('/', webRoutes);

// 6. KHỞI CHẠY SERVER
const PORT = 3000;
app.listen(PORT, () => {
    console.log(`==============================================`);
    console.log(`>>> Server đang chạy tại: http://localhost:${PORT}`);
    console.log(`>>> Trang Admin: http://localhost:${PORT}/admin`);
    console.log(`==============================================`);
});