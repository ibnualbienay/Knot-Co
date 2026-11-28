import { Router } from "express";
import ProductController from "../controllers/product.controller";
import { verifyToken, verifyOwner } from "../middleware/auth";
import { upload } from "../config/multer"; 

const router = Router();

router.get("/", verifyToken, ProductController.getProducts);

router.post("/", verifyToken, verifyOwner, upload.single("image"), ProductController.createProduct);
router.put("/:id", verifyToken, verifyOwner, upload.single("image"), ProductController.updateProduct);
router.delete("/:id", verifyToken, verifyOwner, ProductController.deleteProduct);

export default router;