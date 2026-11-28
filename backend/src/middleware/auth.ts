import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";

export const verifyToken = (req: Request, res: Response, next: NextFunction) => {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(" ")[1]; 
    
    if (!token) {
        return res.status(401).json({ status: "false", message: "Akses ditolak, token tidak ada!" });
    }

    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET as string);
        (req as any).user = decoded; 
        next(); 
    } catch (error) {   
        return res.status(401).json({ status: "false", message: "Token tidak valid atau expired" });
    }
};

export const verifyOwner = (req: Request, res: Response, next: NextFunction) => {
    const user = (req as any).user;
    
    if (user && user.role === 'owner') {
        next(); 
    } else {
        return res.status(403).json({ 
            status: "false", 
            message: "Akses ditolak, fitur ini hanya untuk Owner!" 
        });
    }
};