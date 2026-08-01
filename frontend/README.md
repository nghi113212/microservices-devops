# Frontend - Mini E-commerce Saga Dashboard

Frontend đơn giản (React + TypeScript + Vite) để test 3 service:
`product-service`, `order-service`, `inventory-service`.

## Cài đặt & chạy

```bash
npm install
npm run dev
```

Mặc định chạy ở `http://localhost:5173`.

## Cấu hình endpoint

Sửa file `.env` nếu 3 service của bạn không chạy ở port mặc định:

```
VITE_PRODUCT_API_URL=http://localhost:3000
VITE_ORDER_API_URL=http://localhost:3002
VITE_INVENTORY_API_URL=http://localhost:3003
```

Nếu sau này container hóa frontend và deploy chung docker-compose/K8s với 3
service, đổi các URL này thành domain/service-name tương ứng và rebuild
(`npm run build`), vì Vite inline biến `VITE_*` lúc build, không đọc được lúc
runtime trong container.

## Các màn hình

- **Sản phẩm**: xem danh sách, thêm sản phẩm mới (gọi `product-service`, publish event `products.created`)
- **Đơn hàng**: đặt hàng theo sản phẩm + số lượng (gọi `order-service`), bảng đơn tự
  refresh mỗi 3 giây để thấy trạng thái đổi từ `PENDING` → `CONFIRMED`/`REJECTED`
  khi `inventory-service` xử lý xong qua Kafka
- **Tồn kho**: xem stock hiện tại của từng sản phẩm (gọi `inventory-service`), tự
  refresh mỗi 5 giây

Góc phải trên cùng có 3 chấm tròn báo trạng thái sống/chết của từng service
(gọi `/api/health`), tiện để debug khi 1 service chưa start hoặc bị crash.

## Build production

```bash
npm run build
```

Output nằm ở `dist/`, có thể serve bằng bất kỳ static file server nào (nginx,
serve, hoặc thêm 1 service Node đơn giản) — hoặc containerize bằng Dockerfile
`nginx:alpine` copy `dist/` vào `/usr/share/nginx/html`.
