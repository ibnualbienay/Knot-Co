import { Router } from "express";
import OrderController from "../controllers/order.controller";
import { verifyToken } from "../middleware/auth";

const router = Router();

router.post("/", verifyToken, OrderController.createOrder);
router.get("/", verifyToken, OrderController.getOrders);
router.get("/:id", verifyToken, OrderController.getOrderDetail); // <-- TAMBAHIN INI
router.put("/:id", verifyToken, OrderController.updateOrderStatus);

export default router;