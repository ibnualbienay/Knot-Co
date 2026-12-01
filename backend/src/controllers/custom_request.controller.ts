import { Request, Response } from "express";
import { db } from "../config/db";
import cloudinary from "../config/cloudinary";

export class CustomRequestController {
    // 1. BUAT PERMINTAAN (CUSTOMER)
    createRequest = async (req: Request, res: Response) => {
        const userId = (req as any).user.id;
        const { title, description, budget, owner_id } = req.body; // <-- TAMBAH OWNER_ID
        const file = req.file;

        if (!title || !description || !budget || !owner_id) {
            return res.status(400).json({ status: "false", message: "Data tidak lengkap!" });
        }

        try {
            let imageUrl = null;
            if (file) {
                const b64 = Buffer.from(file.buffer).toString("base64");
                const dataURI = "data:" + file.mimetype + ";base64," + b64;
                const uploadResult = await cloudinary.uploader.upload(dataURI, { folder: "knot_co_custom" });
                imageUrl = uploadResult.secure_url;
            }

            await db.query(
                "INSERT INTO custom_requests (user_id, owner_id, title, description, budget, reference_image) VALUES (?, ?, ?, ?, ?, ?)",
                [userId, owner_id, title, description, budget, imageUrl] // <-- MASUKIN OWNER_ID
            );

            return res.status(201).json({ status: "true", message: "Permintaan custom berhasil dikirim!" });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 2. LIHAT SEMUA PERMINTAAN
    getRequests = async (req: Request, res: Response) => {
        const user = (req as any).user;
        try {
            let query = "";
            let params: any[] = [];

            if (user.role === 'owner') {
                // OWNER CUMA LIHAT REQUEST BUAT TOKONYA
                query = `
                    SELECT cr.*, u.username as customer_name 
                    FROM custom_requests cr 
                    JOIN users u ON cr.user_id = u.id 
                    WHERE cr.owner_id = ?
                    ORDER BY cr.id DESC
                `;
                params = [user.id];
            } else {
                // CUSTOMER LIHAT REQUEST DIA SENDIRI
                query = "SELECT * FROM custom_requests WHERE user_id = ? ORDER BY id DESC";
                params = [user.id];
            }

            const [rows] = await db.query(query, params);
            return res.status(200).json({ status: "true", data: rows });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 3. UPDATE STATUS (OWNER)
    updateStatus = async (req: Request, res: Response) => {
        const id = Number(req.params.id);
        const { status } = req.body;
        const user = (req as any).user;

        if (user.role !== 'owner') {
            return res.status(403).json({ status: "false", message: "Hanya Owner yang bisa mengubah status!" });
        }

        if (!['pending', 'processed', 'completed', 'cancelled'].includes(status)) {
            return res.status(400).json({ status: "false", message: "Status tidak valid!" });
        }

        try {
            // Pastiin yang ngubah status beneran pemilik requestnya
            await db.query("UPDATE custom_requests SET status = ? WHERE id = ? AND owner_id = ?", [status, id, user.id]);
            return res.status(200).json({ status: "true", message: "Status permintaan diupdate!" });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };
}

export default new CustomRequestController();