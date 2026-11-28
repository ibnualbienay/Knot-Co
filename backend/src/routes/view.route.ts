import { Router } from "express";
import { db } from "../config/db";

const router = Router();

// 1. Lihat Semua Users
router.get("/users", async (req, res) => {
    try {
        const [rows] = await db.query("SELECT id, username, email, role, is_verified FROM users");
        res.status(200).json({ status: "true", data: rows });
    } catch (error: any) {
        res.status(500).json({ status: "false", message: error.message });
    }
});

// 2. Lihat Semua Produk
router.get("/products", async (req, res) => {
    try {
        const [rows] = await db.query("SELECT * FROM products");
        res.status(200).json({ status: "true", data: rows });
    } catch (error: any) {
        res.status(500).json({ status: "false", message: error.message });
    }
});

// 3. Lihat Semua Pesanan
router.get("/orders", async (req, res) => {
    try {
        const [rows] = await db.query("SELECT * FROM orders");
        res.status(200).json({ status: "true", data: rows });
    } catch (error: any) {
        res.status(500).json({ status: "false", message: error.message });
    }
});

// 4. Lihat Semua Custom Request
router.get("/custom-requests", async (req, res) => {
    try {
        const [rows] = await db.query("SELECT * FROM custom_requests");
        res.status(200).json({ status: "true", data: rows });
    } catch (error: any) {
        res.status(500).json({ status: "false", message: error.message });
    }
});

export default router;