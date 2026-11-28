import { Request, Response } from "express";
import { db } from "../config/db";

export class OrderController {
    // 1. CREATE ORDER (Support Beda Toko / Multi-Seller)
    createOrder = async (req: Request, res: Response) => {
        const userId = (req as any).user.id;
        const { items, address, payment_method } = req.body;

        if (!items || items.length === 0) {
            return res
                .status(400)
                .json({ status: "false", message: "Keranjang belanja kosong!" });
        }
        if (!address || !payment_method) {
            return res
                .status(400)
                .json({
                    status: "false",
                    message: "Alamat dan metode pembayaran wajib diisi!",
                });
        }

        try {
            // 1. Kelompokin barang berdasarkan owner_id (ID Seller)
            const itemsBySeller: { [key: string]: any[] } = {};

            for (let i = 0; i < items.length; i++) {
                const item = items[i];
                const [productRows]: any = await db.query(
                    "SELECT price, stock, owner_id FROM products WHERE id = ?",
                    [item.product_id],
                );

                if (productRows.length === 0) continue;

                const product = productRows[0];
                if (product.stock < item.quantity) {
                    return res
                        .status(400)
                        .json({
                            status: "false",
                            message: `Stok tidak mencukupi untuk produk ID ${item.product_id}!`,
                        });
                }

                // Kalau belum ada list buat seller ini, bikin array baru
                if (!itemsBySeller[product.owner_id]) {
                    itemsBySeller[product.owner_id] = [];
                }

                // Masukin barang ke list seller yang sesuai
                itemsBySeller[product.owner_id].push({
                    product_id: item.product_id,
                    quantity: item.quantity,
                    price: product.price,
                });
            }

            // 2. Bikin Pesanan (Invoice) TERPISAH untuk masing-masing Seller
            const createdOrderIds = [];

            for (const ownerId in itemsBySeller) {
                const sellerItems = itemsBySeller[ownerId];

                // Bikin 1 Invoice untuk Seller ini
                const [orderResult]: any = await db.query(
                    "INSERT INTO orders (user_id, status, address, payment_method, owner_id) VALUES (?, 'pending', ?, ?, ?)",
                    [userId, address, payment_method, ownerId],
                );
                const orderId = orderResult.insertId;
                createdOrderIds.push(orderId);

                // Masukin barang-barangnya ke Order Detail & Potong Stok
                for (let i = 0; i < sellerItems.length; i++) {
                    const item = sellerItems[i];

                    await db.query(
                        "INSERT INTO order_details (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)",
                        [orderId, item.product_id, item.quantity, item.price],
                    );

                    await db.query("UPDATE products SET stock = stock - ? WHERE id = ?", [
                        item.quantity,
                        item.product_id,
                    ]);
                }
            }

            return res.status(201).json({
                status: "true",
                message: `Pesanan berhasil dibuat! (${createdOrderIds.length} Invoice dibuat)`,
                data: { order_ids: createdOrderIds },
            });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 2. GET ALL ORDERS (Owner liat pesanan tokonya sendiri, Customer liat riwayat belanjanya)
    getOrders = async (req: Request, res: Response) => {
        const user = (req as any).user;
        try {
            let query = "";
            let params: any[] = [];

            if (user.role === "owner") {
                // Owner cuma bisa liat orderan yang masuk ke tokonya (owner_id)
                query = `
                    SELECT o.id, o.status, o.order_date, o.address, o.payment_method, u.username as customer_name 
                    FROM orders o 
                    JOIN users u ON o.user_id = u.id 
                    WHERE o.owner_id = ?
                    ORDER BY o.id DESC
                `;
                params = [user.id];
            } else {
                // Customer liat riwayat pesanan dia sendiri (lengkap sama nama & gambar produk)
                query = `
                    SELECT o.id, o.status, o.order_date, o.address, o.payment_method,
                           GROUP_CONCAT(p.name SEPARATOR ', ') as product_name, 
                           MAX(p.image_url) as product_image
                    FROM orders o 
                    LEFT JOIN order_details od ON o.id = od.order_id
                    LEFT JOIN products p ON od.product_id = p.id
                    WHERE o.user_id = ? 
                    GROUP BY o.id
                    ORDER BY o.id DESC
                `;
                params = [user.id];
            }

            const [rows] = await db.query(query, params);
            return res.status(200).json({ status: "true", data: rows });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 3. GET ORDER DETAIL
    getOrderDetail = async (req: Request, res: Response) => {
        const orderId = Number(req.params.id);
        try {
            const [orderRows]: any = await db.query(
                "SELECT * FROM orders WHERE id = ?",
                [orderId],
            );

            if (orderRows.length === 0) {
                return res
                    .status(404)
                    .json({ status: "false", message: "Pesanan tidak ditemukan" });
            }

            const [items] = await db.query(
                `
                SELECT od.quantity, od.price, p.name, p.image_url
                FROM order_details od
                JOIN products p ON od.product_id = p.id
                WHERE od.order_id = ?
            `,
                [orderId],
            );

            return res.status(200).json({
                status: "true",
                data: { order: orderRows[0], items: items },
            });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };

    // 4. UPDATE STATUS PESANAN (Owner)
    updateOrderStatus = async (req: Request, res: Response) => {
        const orderId = Number(req.params.id);
        const { status } = req.body;
        const user = (req as any).user;

        if (user.role !== "owner") {
            return res
                .status(403)
                .json({
                    status: "false",
                    message: "Hanya Owner yang bisa mengubah status!",
                });
        }

        if (!["pending", "processed", "completed", "cancelled"].includes(status)) {
            return res
                .status(400)
                .json({ status: "false", message: "Status tidak valid!" });
        }

        try {
            await db.query("UPDATE orders SET status = ? WHERE id = ?", [
                status,
                orderId,
            ]);
            return res
                .status(200)
                .json({ status: "true", message: "Status pesanan berhasil diupdate!" });
        } catch (error: any) {
            return res.status(500).json({ status: "false", message: error.message });
        }
    };
}

export default new OrderController();
