const mysql = require('mysql2/promise');

const pool = mysql.createPool({
    host: 'localhost',
    user: 'root',      // Mặc định của XAMPP
    password: '',      // Thường để trống
    database: 'biznews_db',
    waitForConnections: true,
    connectionLimit: 10
});

module.exports = pool;