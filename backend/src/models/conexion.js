const mysql = require('mysql2/promise');
const databaseConfig = require('../config/database');

class Database {
    constructor() {
        this.pool = mysql.createPool(databaseConfig);
    }

    async query(sql, params) {
        try {
            const [rows] = await this.pool.execute(sql, params);
            return rows;
        } catch (error) {
            console.error('Error en consulta SQL:', error.message);
            throw error;
        }
    }

    async execute(sql, params) {
        try {
            const [result] = await this.pool.execute(sql, params);
            return result;
        } catch (error) {
            console.error('Error en ejecución SQL:', error.message);
            throw error;
        }
    }

    async getConnection() {
        return await this.pool.getConnection();
    }

    async close() {
        await this.pool.end();
    }
}

module.exports = new Database();