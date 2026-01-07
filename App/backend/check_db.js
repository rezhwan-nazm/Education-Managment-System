const mysql = require('mysql2/promise');

const dbConfig = {
    host: 'localhost',
    user: 'root',
    password: '', // Default XAMPP password
    database: 'education_app_db'
};

async function checkDb() {
    console.log('Connecting to database...');
    try {
        const connection = await mysql.createConnection(dbConfig);
        console.log('Connected!');

        console.log('\n--- Tables ---');
        const [tables] = await connection.execute('SHOW TABLES');
        if (tables.length === 0) {
            console.log('NO TABLES FOUND! Database is empty.');
        } else {
            for (let row of tables) {
                const tableName = Object.values(row)[0];
                const [count] = await connection.execute(`SELECT COUNT(*) as count FROM ${tableName}`);
                console.log(`- ${tableName}: ${count[0].count} rows`);
            }
        }

        console.log('\n--- Checking Users ---');
        try {
            const [users] = await connection.execute('SELECT * FROM users');
            console.log('Users found:', users);
        } catch (e) {
            console.log('Could not query users table:', e.message);
        }

        await connection.end();
    } catch (e) {
        console.error('DATABASE ERROR:', e.message);
    }
}

checkDb();
