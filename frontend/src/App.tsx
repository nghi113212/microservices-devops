import { useEffect, useState, useCallback } from "react";
import { api, type Product, type Order, type InventoryItem } from "./api";
import "./App.css";

type Tab = "products" | "orders" | "inventory";

function StatusBadge({ status }: { status: Order["status"] }) {
  return <span className={`badge badge-${status.toLowerCase()}`}>{status}</span>;
}

function ServiceStatus() {
  const [status, setStatus] = useState<Record<string, boolean | null>>({
    "product-service": null,
    "order-service": null,
    "inventory-service": null,
  });

  useEffect(() => {
    const check = async () => {
      const [p, o, i] = await Promise.all([
        api.checkHealth(api.endpoints.PRODUCT_API),
        api.checkHealth(api.endpoints.ORDER_API),
        api.checkHealth(api.endpoints.INVENTORY_API),
      ]);
      setStatus({ "product-service": p, "order-service": o, "inventory-service": i });
    };
    check();
    const id = setInterval(check, 5000);
    return () => clearInterval(id);
  }, []);

  return (
    <div className="service-status">
      {Object.entries(status).map(([name, up]) => (
        <span key={name} className="service-pill">
          <span
            className={`dot ${up === null ? "dot-unknown" : up ? "dot-up" : "dot-down"}`}
          />
          {name}
        </span>
      ))}
    </div>
  );
}

function ProductsTab() {
  const [products, setProducts] = useState<Product[]>([]);
  const [name, setName] = useState("");
  const [price, setPrice] = useState("");
  const [stock, setStock] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const load = useCallback(async () => {
    try {
      setProducts(await api.listProducts());
    } catch (err) {
      setError(err instanceof Error ? err.message : "Không tải được danh sách sản phẩm");
    }
  }, []);

  useEffect(() => {
    void api
      .listProducts()
      .then(setProducts)
      .catch((err) =>
        setError(err instanceof Error ? err.message : "Không tải được danh sách sản phẩm"),
      );
  }, []);

  const onSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      await api.createProduct({
        name,
        price: Number(price),
        stock: Number(stock),
      });
      setName("");
      setPrice("");
      setStock("");
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Tạo sản phẩm thất bại");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="panel">
      <form className="form-row" onSubmit={onSubmit}>
        <input
          placeholder="Tên sản phẩm"
          value={name}
          onChange={(e) => setName(e.target.value)}
          required
        />
        <input
          placeholder="Giá"
          type="number"
          min="0"
          step="0.01"
          value={price}
          onChange={(e) => setPrice(e.target.value)}
          required
        />
        <input
          placeholder="Tồn kho ban đầu"
          type="number"
          min="0"
          value={stock}
          onChange={(e) => setStock(e.target.value)}
          required
        />
        <button type="submit" disabled={loading}>
          {loading ? "Đang tạo..." : "Thêm sản phẩm"}
        </button>
      </form>

      {error && <p className="error-text">{error}</p>}

      <table className="data-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Tên</th>
            <th>Giá</th>
          </tr>
        </thead>
        <tbody>
          {products.length === 0 && (
            <tr>
              <td colSpan={3} className="empty-cell">
                Chưa có sản phẩm nào.
              </td>
            </tr>
          )}
          {products.map((p) => (
            <tr key={p._id}>
              <td className="mono">{p._id}</td>
              <td>{p.name}</td>
              <td>{p.price.toLocaleString("vi-VN")} đ</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function OrdersTab() {
  const [orders, setOrders] = useState<Order[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [productId, setProductId] = useState("");
  const [quantity, setQuantity] = useState("1");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const loadOrders = useCallback(async () => {
    try {
      setOrders(await api.listOrders());
    } catch (err) {
      setError(err instanceof Error ? err.message : "Không tải được danh sách đơn hàng");
    }
  }, []);

  useEffect(() => {
    api.listProducts().then(setProducts).catch(() => {});
    void api
      .listOrders()
      .then(setOrders)
      .catch((err) =>
        setError(err instanceof Error ? err.message : "Không tải được danh sách đơn hàng"),
      );
    // Poll vì saga xử lý bất đồng bộ qua Kafka - status đổi dần theo thời gian
    const id = setInterval(loadOrders, 3000);
    return () => clearInterval(id);
  }, [loadOrders]);

  const onSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      await api.createOrder({ productId, quantity: Number(quantity) });
      setQuantity("1");
      await loadOrders();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Tạo đơn hàng thất bại");
    } finally {
      setLoading(false);
    }
  };

  const productName = (id: string) =>
    products.find((p) => p._id === id)?.name || id;

  return (
    <div className="panel">
      <form className="form-row" onSubmit={onSubmit}>
        <select
          value={productId}
          onChange={(e) => setProductId(e.target.value)}
          required
        >
          <option value="" disabled>
            Chọn sản phẩm
          </option>
          {products.map((p) => (
            <option key={p._id} value={p._id}>
              {p.name}
            </option>
          ))}
        </select>
        <input
          type="number"
          min="1"
          value={quantity}
          onChange={(e) => setQuantity(e.target.value)}
          required
        />
        <button type="submit" disabled={loading || !productId}>
          {loading ? "Đang đặt..." : "Đặt hàng"}
        </button>
      </form>

      {error && <p className="error-text">{error}</p>}
      <p className="hint-text">
        Trạng thái đơn cập nhật tự động mỗi 3 giây (đang chờ inventory-service xử lý qua Kafka).
      </p>

      <table className="data-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Sản phẩm</th>
            <th>Số lượng</th>
            <th>Trạng thái</th>
          </tr>
        </thead>
        <tbody>
          {orders.length === 0 && (
            <tr>
              <td colSpan={4} className="empty-cell">
                Chưa có đơn hàng nào.
              </td>
            </tr>
          )}
          {orders.map((o) => (
            <tr key={o._id}>
              <td className="mono">{o._id}</td>
              <td>{productName(o.productId)}</td>
              <td>{o.quantity}</td>
              <td>
                <StatusBadge status={o.status} />
                {o.status === "REJECTED" && o.rejectReason && (
                  <span className="reject-reason"> ({o.rejectReason})</span>
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function InventoryTab() {
  const [inventory, setInventory] = useState<InventoryItem[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    api.listProducts().then(setProducts).catch(() => {});

    const load = async () => {
      try {
        setInventory(await api.listInventory());
      } catch (err) {
        setError(err instanceof Error ? err.message : "Không tải được tồn kho");
      }
    };
    load();
    const id = setInterval(load, 5000);
    return () => clearInterval(id);
  }, []);

  const productName = (id: string) =>
    products.find((p) => p._id === id)?.name || id;

  return (
    <div className="panel">
      {error && <p className="error-text">{error}</p>}
      <table className="data-table">
        <thead>
          <tr>
            <th>Sản phẩm</th>
            <th>Tồn kho</th>
          </tr>
        </thead>
        <tbody>
          {inventory.length === 0 && (
            <tr>
              <td colSpan={2} className="empty-cell">
                Chưa có dữ liệu tồn kho. Inventory được tạo tự động khi có sản phẩm mới
                (qua event <code>products.created</code>).
              </td>
            </tr>
          )}
          {inventory.map((item) => (
            <tr key={item._id}>
              <td>{productName(item.productId)}</td>
              <td>{item.stock}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function App() {
  const [tab, setTab] = useState<Tab>("products");

  return (
    <div className="app-shell">
      <header className="app-header">
        <div>
          <h1>Mini E-commerce · Saga Dashboard</h1>
          <p className="subtitle">
            product-service · order-service · inventory-service — giao tiếp qua Kafka
          </p>
        </div>
        <ServiceStatus />
      </header>

      <nav className="tabs">
        <button
          className={tab === "products" ? "tab active" : "tab"}
          onClick={() => setTab("products")}
        >
          Sản phẩm
        </button>
        <button
          className={tab === "orders" ? "tab active" : "tab"}
          onClick={() => setTab("orders")}
        >
          Đơn hàng
        </button>
        <button
          className={tab === "inventory" ? "tab active" : "tab"}
          onClick={() => setTab("inventory")}
        >
          Tồn kho
        </button>
      </nav>

      <main>
        {tab === "products" && <ProductsTab />}
        {tab === "orders" && <OrdersTab />}
        {tab === "inventory" && <InventoryTab />}
      </main>
    </div>
  );
}

export default App;
