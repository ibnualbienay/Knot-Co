import { Router } from "express";
import CustomRequestController from "../controllers/custom_request.controller";
import { verifyToken } from "../middleware/auth";
import { upload } from "../config/multer";

const router = Router();

router.post("/", verifyToken, upload.single('reference_image'), CustomRequestController.createRequest);
router.get("/", verifyToken, CustomRequestController.getRequests);
router.put("/:id", verifyToken, CustomRequestController.updateStatus);

export default router;