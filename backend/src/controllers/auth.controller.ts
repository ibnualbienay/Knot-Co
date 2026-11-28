import { Request, Response } from "express";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { db } from "../config/db";
import cloudinary from "../config/cloudinary";

export class AuthController {
    
    register = async (req: Request, res: Response) => {
        const { username, email, password, role } = req.body;
        if (!username || !email || !password) return res.status(400).json({ status: "false", message: "Data wajib diisi!" });

        try {
            const hashedPassword = await bcrypt.hash(password, 10);
            const userRole = role === 'owner' ? 'owner' : 'customer';
            await db.query(
                "INSERT INTO users (username, email, password, role) VALUES (?, ?, ?, ?)",
                [username, email, hashedPassword, userRole]
            );
            return res.status(201).json({ status: "true", message: "Registrasi berhasil!", data: null });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: "Gagal mendaftar, email mungkin sudah dipakai" });
        }
    };

    login = async (req: Request, res: Response) => {
        const { email, password } = req.body;
        if (!email || !password) return res.status(400).json({ status: "false", message: "Email dan password wajib diisi" });

        try {
            const [rows]: any = await db.query("SELECT * FROM users WHERE email = ?", [email]);
            const user = rows[0];
            if (!user) return res.status(404).json({ status: "false", message: "User tidak ditemukan" });

            const isMatch = await bcrypt.compare(password, user.password);
            if (!isMatch) return res.status(401).json({ status: "false", message: "Password salah" });

            const token = jwt.sign(
                { id: user.id, username: user.username, role: user.role },
                process.env.JWT_SECRET as string,
                { expiresIn: "1d" }
            );

            return res.status(200).json({
                status: "true",
                message: "Login berhasil",
                data: { token, role: user.role },
            });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: "Terjadi kesalahan server" });
        }
    };

    getProfile = async (req: Request, res: Response) => {
        const userId = (req as any).user.id;
        try {
            // TAMBAHIN is_verified, ktp_image, phone_number DISINI
            const [rows]: any = await db.query(
                "SELECT id, username, email, role, bio, profile_picture, address, is_verified, ktp_image, phone_number FROM users WHERE id = ?",
                [userId]
            );
            return res.status(200).json({ status: "true", message: "Profil diambil", data: { user: rows[0] } });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    updateProfile = async (req: Request, res: Response) => {
        const userId = (req as any).user.id;
        const { username, bio, address } = req.body;
        const file = req.file;

        try {
            let imageUrl = undefined;
            if (file) {
                const b64 = Buffer.from(file.buffer).toString("base64");
                const dataURI = "data:" + file.mimetype + ";base64," + b64;
                const uploadResult = await cloudinary.uploader.upload(dataURI, { folder: "knot_co_profiles" });
                imageUrl = uploadResult.secure_url;
            }

            if (imageUrl) {
                await db.query("UPDATE users SET username = ?, bio = ?, address = ?, profile_picture = ? WHERE id = ?", [username, bio, address, imageUrl, userId]);
            } else {
                await db.query("UPDATE users SET username = ?, bio = ?, address = ? WHERE id = ?", [username, bio, address, userId]);
            }

            return res.status(200).json({ status: "true", message: "Profil berhasil diupdate!" });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // FUNGSI BARU: VERIFIKASI PENJUAL
    verifySeller = async (req: Request, res: Response) => {
        const userId = (req as any).user.id;
        const { phone_number } = req.body;
        const file = req.file;

        if (!phone_number || !file) {
            return res.status(400).json({ status: "false", message: "No HP dan Foto KTP wajib diisi!" });
        }

        try {
            // Upload KTP ke Cloudinary
            const b64 = Buffer.from(file.buffer).toString("base64");
            const dataURI = "data:" + file.mimetype + ";base64," + b64;
            const uploadResult = await cloudinary.uploader.upload(dataURI, { folder: "knot_co_ktp" });
            
            // Update status user jadi terverifikasi
            await db.query(
                "UPDATE users SET is_verified = 1, ktp_image = ?, phone_number = ? WHERE id = ?",
                [uploadResult.secure_url, phone_number, userId]
            );

            return res.status(200).json({ status: "true", message: "Verifikasi berhasil! Akun Anda sekarang terverifikasi." });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };
}

export default new AuthController();