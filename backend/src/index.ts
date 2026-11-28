import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import authRoutes from "./routes/auth.route";
import productRoutes from "./routes/product.route";
import orderRoutes from "./routes/order.route";
import customRequestRoutes from "./routes/custom_request.route";
import viewRoutes from "./routes/view.route"; 

dotenv.config();

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
    res.status(200).json({
        status: "true",
        message: "KNOT & CO. API jalan"
    });
});

app.use("/api/auth", authRoutes);
app.use("/api/products", productRoutes);
app.use("/api/orders", orderRoutes); 
app.use("/api/custom-requests", customRequestRoutes);
app.use("/api/view", viewRoutes); 

export default app;