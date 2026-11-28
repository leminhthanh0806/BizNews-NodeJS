const express = require('express');
const router = express.Router();
const pool = require('../config/db'); 
const db = require('../config/db');

// THÔNG TIN CHUNG (Để hiện ở Footer/Header)
const websiteInfo = {
    address: "65 Huỳnh Thúc Kháng, Quận 1, TP.HCM",
    phone: "0123 456 789",
    email: "info@biznews.com",
    facebook: "https://facebook.com/tranthanh",
    twitter: "https://twitter.com",
    youtube: "https://youtube.com",
    instagram: "https://instagram.com",
    linkedin: "https://linkedin.com",
    copyright: "2026 BizNews - Cao Thắng"
};
// 1. HÀM CHẶN CỬA (MIDDLEWARE) - QUAN TRỌNG
// ==========================================
function isAdmin(req, res, next) {
    // Nếu có session adminId thì cho đi tiếp, không thì đá về login
    if (req.session && req.session.adminId) {
        return next();
    }
    res.redirect('/admin/login');
}

// ==========================================
// 2. ROUTE ĐĂNG NHẬP (Dành cho Admin)
// ==========================================

// Hiện trang nhập tài khoản
router.get('/admin/login', (req, res) => {
    res.render('admin/login', { layout: false }); // Trang login không cần sidebar
});

// Xử lý khi nhấn nút Đăng nhập
router.post('/admin/login', async (req, res) => {
    const { username, password } = req.body;
    try {
        // Kiểm tra chứng thực từ CSDL
        const [users] = await pool.query('SELECT * FROM users WHERE username = ? AND password = ?', [username, password]);
        
        if (users.length > 0) {
            req.session.adminId = users[0].id; // Lưu ID vào session
            req.session.username = users[0].username;
            res.redirect('/admin');
        } else {
            res.send('<script>alert("Sai tài khoản!"); window.location.href="/admin/login";</script>');
        }
    } catch (error) {
        res.status(500).send("Lỗi đăng nhập");
    }
});

// Đăng xuất
router.get('/admin/logout', (req, res) => {
    req.session.destroy(); // Xóa sạch session
    res.redirect('/admin/login');
});

// --- 1. ROUTE TRANG CHỦ (ĐÃ FIX LỌC BẢN NHÁP) ---
router.get('/', async (req, res) => {
    try {
        const [categories] = await pool.query('SELECT * FROM categories');
        
        // 1. Lấy tin mới nhất: Chỉ lấy bài có status = 1
        const [latestNews] = await pool.query(`
            SELECT n.*, c.name as category_name 
            FROM news n 
            JOIN categories c ON n.category_id = c.id 
            WHERE n.status = 1 
            ORDER BY n.created_at DESC LIMIT 10`);

        // 2. Lấy tin xem nhiều: Cũng chỉ lấy bài có status = 1
        const [popularNews] = await pool.query(`
            SELECT * FROM news 
            WHERE status = 1 
            ORDER BY views DESC LIMIT 5`);

        res.render('index', { categories, latestNews, popularNews, websiteInfo });
    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi trang chủ");
    }
});

// --- 2. ROUTE TÌM KIẾM TOÀN TRANG (CÂU 4) ---
router.get('/search', async (req, res) => {
    const keyword = req.query.keyword || ''; 
    const page = parseInt(req.query.page) || 1;
    const limit = 4;
    const offset = (page - 1) * limit;

    try {
        const [categories] = await pool.query('SELECT * FROM categories');
        const sql = `SELECT n.*, c.name as category_name FROM news n 
                     JOIN categories c ON n.category_id = c.id 
                     WHERE n.title LIKE ? OR n.summary LIKE ?
                     ORDER BY n.created_at DESC LIMIT ? OFFSET ?`;
        const params = [`%${keyword}%`, `%${keyword}%`, limit, offset];

        const [newsByCategory] = await pool.query(sql, params);
        const [totalCount] = await pool.query(
            `SELECT COUNT(*) as total FROM news WHERE title LIKE ? OR summary LIKE ?`, 
            [`%${keyword}%`, `%${keyword}%`]
        );
        
        const totalResults = totalCount[0].total;
        const totalPages = Math.ceil(totalResults / limit);
        const [popularNews] = await pool.query('SELECT * FROM news ORDER BY views DESC LIMIT 5');

        res.render('category', { 
            categories, newsByCategory, popularNews, websiteInfo,
            currentCategory: { name: `Kết quả cho: "${keyword}"` },
            currentPage: page, totalPages, totalResults, search: keyword
        });
    } catch (error) {
        res.status(500).send("Lỗi tìm kiếm");
    }
});

// --- 3. ROUTE CHI TIẾT BÀI VIẾT + TĂNG VIEW (CÂU 5) ---
router.get('/news/:id', async (req, res) => {
    const newsId = req.params.id;
    try {
        // 1. Chỉ tăng lượt xem nếu bài viết đó ĐÃ ĐĂNG (status = 1)
        const [updateResult] = await pool.query(
            'UPDATE news SET views = views + 1 WHERE id = ? AND status = 1', 
            [newsId]
        );

        // Nếu không có dòng nào được update (nghĩa là ID sai hoặc là Bản nháp)
        if (updateResult.affectedRows === 0) {
            return res.status(404).send("Bài viết không tồn tại hoặc chưa được xuất bản!");
        }

        const [categories] = await pool.query('SELECT * FROM categories');
        
        // 2. Lấy chi tiết bài viết (Phải khớp status = 1)
        const [newsResult] = await pool.query(`
            SELECT n.*, c.name as category_name 
            FROM news n 
            JOIN categories c ON n.category_id = c.id 
            WHERE n.id = ? AND n.status = 1`, [newsId]);
        
        const post = newsResult[0];

        // 3. Lấy tin liên quan (Cũng phải là tin Đã đăng)
        const [relatedNews] = await pool.query(
            'SELECT * FROM news WHERE category_id = ? AND id != ? AND status = 1 ORDER BY created_at DESC LIMIT 3', 
            [post.category_id, newsId]
        );

        // 4. Lấy bình luận (Giữ nguyên vì bình luận theo ID bài viết)
        const [comments] = await pool.query(
            'SELECT * FROM comments WHERE news_id = ? ORDER BY created_at DESC', 
            [newsId]
        );

        // 5. Lấy tin xem nhiều (Chỉ hiện tin Đã đăng ở sidebar)
        const [popularNews] = await pool.query(
            'SELECT * FROM news WHERE status = 1 ORDER BY views DESC LIMIT 5'
        );

        res.render('single', { 
            categories, post, relatedNews, popularNews, websiteInfo, comments 
        });
    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi trang chi tiết");
    }
});

// --- 4. ROUTE LƯU BÌNH LUẬN (CÂU 5) ---
router.post('/comment', async (req, res) => {
    const { news_id, email, content } = req.body;
    
    // Kiểm tra dữ liệu đầu vào cơ bản
    if(!email || !content) {
        return res.send('<script>alert("Vui lòng nhập đủ thông tin!"); window.history.back();</script>');
    }

    try {
        await pool.query('INSERT INTO comments (news_id, email, content) VALUES (?, ?, ?)', 
            [news_id, email, content]);
        
        // Sau khi lưu xong, quay lại đúng bài viết đó
        res.redirect(`/news/${news_id}`);
    } catch (error) {
        console.error(error);
        res.send('<script>alert("Lỗi bình luận!"); window.history.back();</script>');
    }
});

// --- 5. ROUTE DANH MỤC (PHÂN TRANG) ---
router.get('/category/:id', async (req, res) => {
    const categoryId = req.params.id;
    const page = parseInt(req.query.page) || 1; 
    const limit = 4; 
    const offset = (page - 1) * limit;

    try {
        const [categories] = await pool.query('SELECT * FROM categories');
        const currentCategory = categories.find(c => c.id == categoryId) || { name: 'Tin tức' };
        
        const [newsByCategory] = await pool.query(`
            SELECT n.*, c.name as category_name FROM news n 
            JOIN categories c ON n.category_id = c.id 
            WHERE n.category_id = ? ORDER BY n.created_at DESC LIMIT ? OFFSET ?`, 
            [categoryId, limit, offset]);

        const [totalCount] = await pool.query('SELECT COUNT(*) as total FROM news WHERE category_id = ?', [categoryId]);
        const totalResults = totalCount[0].total;
        const [popularNews] = await pool.query('SELECT * FROM news ORDER BY views DESC LIMIT 5');

        res.render('category', { 
            categories, newsByCategory, popularNews, currentCategory, websiteInfo,
            currentPage: page, totalPages: Math.ceil(totalResults / limit), totalResults, search: ''
        });
    } catch (error) {
        res.status(500).send("Lỗi danh mục");
    }
});
// --- 7. ROUTE NEWSLETTER ---
router.post('/subscribe', async (req, res) => {
    const { email } = req.body;
    try {
        await pool.query('INSERT INTO subscribers (email) VALUES (?)', [email]);
        res.send('<script>alert("Đăng ký thành công!"); window.location.href="/";</script>');
    } catch (error) {
        res.send('<script>alert("Email đã tồn tại!"); window.location.href="/";</script>');
    }
});
// --- 8. ROUTE GỬI LIÊN HỆ (CÂU 6) ---
router.post('/send-contact', async (req, res) => {
    const { name, email, phone, subject, message } = req.body;
    try {
        await pool.query(
            'INSERT INTO contacts (name, email, phone, subject, message) VALUES (?, ?, ?, ?, ?)',
            [name, email, phone, subject, message]
        );
        res.send('<script>alert("Cảm ơn bạn! Liên hệ đã được gửi."); window.history.back();</script>');
    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi gửi liên hệ");
    }
});

// --- 6. ROUTE ADMIN (Dành cho Dashboard quản lý) ---
// --- 6. ROUTE ADMIN (Dashboard thật) ---
router.get('/admin', isAdmin, async (req, res) => {
    try {
        // 1. Đếm tổng số bài viết
        const [newsCount] = await pool.query('SELECT COUNT(*) as total FROM news');
        
        // 2. Đếm tổng số danh mục
        const [categoryCount] = await pool.query('SELECT COUNT(*) as total FROM categories');

        res.render('admin/dashboard', { 
            websiteInfo, 
            adminName: req.session.username,
            stats: {
                news: newsCount[0].total,
                categories: categoryCount[0].total
            }
        }); 
    } catch (error) {
        console.error("Lỗi lấy thống kê:", error);
        res.status(500).send("Lỗi tải bảng điều khiển");
    }
});
// 7===== QUẢN LÝ BÀI VIẾT (ROUTE: /admin/posts) =====
router.get('/admin/posts', isAdmin, async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1; // Trang hiện tại
        const limit = 5; // Số bài mỗi trang
        const offset = (page - 1) * limit;
        const search = req.query.search || ''; // Từ khóa tìm kiếm

        // 1. Lấy danh sách bài viết JOIN với Categories để lấy tên chuyên mục
        const sql = `
            SELECT n.*, c.name as category_name 
            FROM news n 
            LEFT JOIN categories c ON n.category_id = c.id 
            WHERE n.title LIKE ? 
            ORDER BY n.created_at DESC 
            LIMIT ? OFFSET ?`;
        
        const [newsList] = await pool.query(sql, [`%${search}%`, limit, offset]);
        
        // 2. Đếm tổng số bài để làm phân trang
        const [total] = await pool.query('SELECT COUNT(*) as total FROM news WHERE title LIKE ?', [`%${search}%`]);
        const totalPages = Math.ceil(total[0].total / limit);

        // 3. Render giao diện
        res.render('admin/news-list', { 
            newsList, 
            adminName: req.session.username, // Tránh lỗi Header
            currentPage: page,
            totalPages,
            search
        });
    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi tải danh sách bài viết");
    }
});
// --- 1. HIỆN FORM THÊM BÀI VIẾT ---
router.get('/admin/news/add', isAdmin, async (req, res) => {
    try {
        const [categories] = await pool.query('SELECT * FROM categories');
        res.render('admin/news-add', { 
            categories, 
            adminName: req.session.username // Để không lỗi Header
        });
    } catch (error) {
        res.status(500).send("Lỗi tải form");
    }
});

// --- XỬ LÝ LƯU BÀI VIẾT MỚI ---
router.post('/admin/news/add', isAdmin, async (req, res) => {
    const { title, category_id, image_url, summary, content, author } = req.body;
    try {
        // Thêm trường 'status' với giá trị là 1 vào câu lệnh INSERT
        const sql = `INSERT INTO news (title, category_id, image_url, summary, content, author, views, status) 
                     VALUES (?, ?, ?, ?, ?, ?, 0, 1)`;
        
        await pool.query(sql, [title, category_id, image_url, summary, content, author]);
        
        res.redirect('/admin/posts'); 
    } catch (error) {
        console.error("Lỗi SQL:", error);
        res.status(500).send("Lỗi khi lưu bài viết: " + error.message);
    }
});

// --- 3. XOÁ BÀI VIẾT ---
router.get('/admin/news/delete/:id', isAdmin, async (req, res) => {
    try {
        await pool.query('DELETE FROM news WHERE id = ?', [req.params.id]);
        res.redirect('/admin/posts');
    } catch (error) {
        res.status(500).send("Lỗi khi xoá");
    }
});
// --- 1. HIỆN FORM CHỈNH SỬA ---
router.get('/admin/news/edit/:id', isAdmin, async (req, res) => {
    try {
        const [news] = await pool.query('SELECT * FROM news WHERE id = ?', [req.params.id]);
        const [categories] = await pool.query('SELECT * FROM categories');
        
        if (news.length > 0) {
            res.render('admin/news-edit', { 
                item: news[0], 
                categories, 
                adminName: req.session.username 
            });
        } else {
            res.status(404).send("Không tìm thấy bài viết");
        }
    } catch (error) {
        res.status(500).send("Lỗi hệ thống");
    }
});

// --- 2. XỬ LÝ CẬP NHẬT (SỬA) ---
router.post('/admin/news/edit/:id', isAdmin, async (req, res) => {
    const { title, category_id, image_url, summary, content, status } = req.body;
    try {
        const sql = `UPDATE news SET title=?, category_id=?, image_url=?, summary=?, content=?, status=? WHERE id=?`;
        await pool.query(sql, [title, category_id, image_url, summary, content, status, req.params.id]);
        res.redirect('/admin/posts');
    } catch (error) {
        res.status(500).send("Lỗi khi cập nhật");
    }
});

// ===== XEM DANH SÁCH CHỦ ĐỀ (CÂU 8)=====
router.get('/admin/categories', isAdmin, async (req, res) => {
    try {
        const [categories] = await pool.query('SELECT * FROM categories ORDER BY id DESC');
        res.render('admin/categories-list', { 
            categories,
            adminName: req.session.username
        });
    } catch (error) {
        res.status(500).send("Lỗi Server");
    }
});


// ===== FORM THÊM CHỦ ĐỀ =====
router.get('/admin/categories/add', isAdmin, (req, res) => {
    res.render('admin/category-add');
});

// ===== THÊM CHỦ ĐỀ =====
router.post('/admin/categories/add', isAdmin, async (req, res) => {
    try {
        const { name } = req.body;

        await pool.query(
            'INSERT INTO categories (name) VALUES (?)',
            [name]
        );

        res.redirect('/admin/categories');

    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi thêm chủ đề");
    }
});


// ===== FORM SỬA CHỦ ĐỀ =====
router.get('/admin/categories/edit/:id', isAdmin, async (req, res) => {
    try {
        const id = req.params.id;

        const [rows] = await pool.query(
            'SELECT * FROM categories WHERE id = ?',
            [id]
        );
        res.render('admin/category-edit', { category: rows[0] });
    } catch (error) {
        res.status(500).send("Lỗi load dữ liệu");
    }
});


// ===== UPDATE CHỦ ĐỀ =====
router.post('/admin/categories/update/:id', isAdmin, async (req, res) => {
    try {
        const id = req.params.id;
        const { name } = req.body;
        await pool.query(
            'UPDATE categories SET name = ? WHERE id = ?',
            [name, id]
        );
        res.redirect('/admin/categories');

    } catch (error) {
        res.status(500).send("Lỗi update");
    }
});


// ===== XOÁ CHỦ ĐỀ =====
router.get('/admin/categories/delete/:id', isAdmin, async (req, res) => {
    try {
        const id = req.params.id;

        // check có bài viết không
        const [rows] = await pool.query(
            'SELECT * FROM articles WHERE category_id = ?',
            [id]
        );
        if (rows.length > 0) {
            return res.send(`
                <script>
                    alert("Không thể xóa! Chủ đề đang có bài viết.");
                    window.history.back();
                </script>
            `);
        }
        await pool.query(
            'DELETE FROM categories WHERE id = ?',
            [id]
        );
        res.redirect('/admin/categories');
    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi xoá");
    }
});
// ===== XEM DANH SÁCH LIÊN HỆ (CÂU 9)=====
router.get('/admin/contacts', isAdmin, async (req, res) => {
    try {
        const [contacts] = await pool.query('SELECT * FROM contacts ORDER BY created_at DESC');
        res.render('admin/contacts', { 
            contacts, 
            adminName: req.session.username // Trang này mày đang viết đúng này
        }); 
    } catch (error) {
        res.status(500).send("Lỗi Server");
    }
});
// --- DUYỆT LIÊN HỆ  ---
router.get('/admin/contacts/approve/:id',isAdmin,async (req, res) => {
    try {
        const id = req.params.id;
        // Cập nhật trạng thái = 1 (đã duyệt)
        await pool.query(`
            UPDATE contacts 
            SET status = 1 
            WHERE id = ?
        `, [id]);
        // Quay lại trang danh sách
        res.redirect('/admin/contacts');
    } catch (error) {
        console.error("Lỗi duyệt:", error);
        res.status(500).send("Lỗi Server");
    }
});
// --- XOÁ LIÊN HỆ ---
router.get('/admin/contacts/delete/:id',isAdmin,async (req, res) => {
    try {
        const id = req.params.id;

        // Xoá theo ID
        await pool.query(`
            DELETE FROM contacts 
            WHERE id = ?
        `, [id]);

        res.redirect('/admin/contacts');

    } catch (error) {
        console.error("Lỗi xoá:", error);
        res.status(500).send("Lỗi Server");
    }
});

// ===== XEM DANH SÁCH EMAIL ĐĂNG KÝ(Câu 10) =====
router.get('/admin/subscribers', isAdmin, async (req, res) => {
    try {
        const [subs] = await pool.query(
            'SELECT * FROM subscribers ORDER BY created_at DESC'
        );
        res.render('admin/subscribers', { subscribers: subs });
    } catch (error) {
        console.error(error);
        res.status(500).send("Lỗi Server");
    }
});
module.exports = router;