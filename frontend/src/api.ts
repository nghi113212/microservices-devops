// Địa chỉ 3 service, đọc từ biến môi trường (.env), có fallback cho local dev
const PRODUCT_API = import.meta.env.VITE_PRODUCT_API_URL || "http://localhost:3000";
const ORDER_API = import.meta.env.VITE_ORDER_API_URL || "http://localhost:3002";
const INVENTORY_API = import.meta.env.VITE_INVENTORY_API_URL || "http://localhost:3003";

export type Product = {
  _id: string;
  name: string;
  price: number;
};

export type Order = {
  _id: string;
  productId: string;
  quantity: number;
  status: "PENDING" | "CONFIRMED" | "REJECTED";
  rejectReason?: string;
};

export type InventoryItem = {
  _id: string;
  productId: string;
  stock: number;
};

async function handle<T>(res: Response): Promise<T> {
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.message || `Request failed with status ${res.status}`);
  }
  return res.json();
}

export const api = {
  // --- product-service ---
  listProducts: (): Promise<Product[]> =>
    fetch(`${PRODUCT_API}/api/products`).then((r) => handle(r)),

  createProduct: (input: { name: string; price: number; stock: number }): Promise<Product> =>
    fetch(`${PRODUCT_API}/api/products`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(input),
    }).then((r) => handle(r)),

  // --- order-service ---
  listOrders: (): Promise<Order[]> =>
    fetch(`${ORDER_API}/api/orders`).then((r) => handle(r)),

  createOrder: (input: { productId: string; quantity: number }): Promise<Order> =>
    fetch(`${ORDER_API}/api/orders`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(input),
    }).then((r) => handle(r)),

  // --- inventory-service ---
  listInventory: (): Promise<InventoryItem[]> =>
    fetch(`${INVENTORY_API}/api/inventory`).then((r) => handle(r)),

  // --- health checks, dùng để hiện trạng thái kết nối trên UI ---
  checkHealth: async (baseUrl: string): Promise<boolean> => {
    try {
      const res = await fetch(`${baseUrl}/api/health`);
      return res.ok;
    } catch {
      return false;
    }
  },

  endpoints: { PRODUCT_API, ORDER_API, INVENTORY_API },
};
