import { Router } from "express";
import AuthController from "../controllers/auth.controller";
import { verifyToken } from "../middleware/auth";
import { upload } from "../config/multer";

const router = Router();

router.post("/register", AuthController.register);
router.post("/login", AuthController.login);
router.get("/profile", verifyToken, AuthController.getProfile);
router.put("/profile", verifyToken, upload.single('profile_picture'), AuthController.updateProfile);

// ENDPOINT BARU UNTUK VERIFIKASI
router.put("/verify", verifyToken, upload.single('ktp_image'), AuthController.verifySeller);

export default router;