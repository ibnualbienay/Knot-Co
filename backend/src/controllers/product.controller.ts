import { Request, Response } from "express";
import { db } from "../config/db";
import cloudinary from "../config/cloudinary";

export class ProductController {
    
    // 1. GET PRODUCTS (Beda tampilan buat Owner & Customer)
    getProducts = async (req: Request, res: Response) => {
        const user = (req as any).user; 
        try {
            let query = "";
            let params: any[] = [];

            // Kalau Owner: Cuma tampilin produk milik toko dia sendiri
            if (user.role === 'owner') {
                query = `
                    SELECT p.*, c.name as category_name 
                    FROM products p 
                    LEFT JOIN categories c ON p.category_id = c.id 
                    WHERE p.is_active = 1 AND p.owner_id = ?
                    ORDER BY p.id DESC
                `;
                params = [user.id];
            } else {
                // Kalau Customer: Tampilin semua produk dari semua toko
                query = `
                    SELECT p.*, c.name as category_name 
                    FROM products p 
                    LEFT JOIN categories c ON p.category_id = c.id 
                    WHERE p.is_active = 1
                    ORDER BY p.id DESC
                `;
            }

            const [rows] = await db.query(query, params);
            return res.status(200).json({
                status: "true",
                message: "Data produk berhasil diambil",
                data: rows,
            });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 2. CREATE PRODUCT (Nyimpen owner_id)
    createProduct = async (req: Request, res: Response) => {
        const { name, price, stock, description, category_id } = req.body;
        const file = req.file;
        const ownerId = (req as any).user.id; // Ambil ID Owner yang lagi login

        if (!name || !price || !stock || !category_id) {
            return res.status(400).json({ status: "false", message: "Nama, harga, stok, dan kategori wajib diisi!" });
        }

        try {
            let imageUrl = null;

            if (file) {
                const b64 = Buffer.from(file.buffer).toString("base64");
                const dataURI = "data:" + file.mimetype + ";base64," + b64;
                const uploadResult = await cloudinary.uploader.upload(dataURI, { folder: "knot_co_products" });
                imageUrl = uploadResult.secure_url;
            }

            await db.query(
                "INSERT INTO products (name, price, stock, description, category_id, image_url, owner_id, is_active) VALUES (?, ?, ?, ?, ?, ?, ?, 1)",
                [name, price, stock, description, category_id, imageUrl, ownerId]
            );

            return res.status(201).json({ status: "true", message: "Produk rajutan berhasil ditambahkan!", data: null });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 3. UPDATE PRODUCT
    updateProduct = async (req: Request, res: Response) => {
        const id = Number(req.params.id);
        const { name, price, stock, description, category_id } = req.body;
        const file = req.file;

        try {
            let imageUrl = undefined;
            if (file) {
                const b64 = Buffer.from(file.buffer).toString("base64");
                const dataURI = "data:" + file.mimetype + ";base64," + b64;
                const uploadResult = await cloudinary.uploader.upload(dataURI, { folder: "knot_co_products" });
                imageUrl = uploadResult.secure_url;
            }

            if (imageUrl) {
                await db.query("UPDATE products SET name=?, price=?, stock=?, description=?, category_id=?, image_url=? WHERE id=?", [name, price, stock, description, category_id, imageUrl, id]);
            } else {
                await db.query("UPDATE products SET name=?, price=?, stock=?, description=?, category_id=? WHERE id=?", [name, price, stock, description, category_id, id]);
            }

            return res.status(200).json({ status: "true", message: "Produk berhasil diupdate!" });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 4. DELETE PRODUCT (Soft Delete)
    deleteProduct = async (req: Request, res: Response) => {
        const id = Number(req.params.id);
        try {
            // Cuma ngubah status is_active jadi 0, biar riwayat pesanan aman
            await db.query("UPDATE products SET is_active = 0 WHERE id = ?", [id]);
            return res.status(200).json({ status: "true", message: "Produk berhasil dihapus dari etalase!" });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };
}

export default new ProductController();