# AdventureWorksLT – Bộ truy vấn SQL phân tích dữ liệu bán hàng

Dự án bao gồm các truy vấn T-SQL trên database **AdventureWorksLT**, phục vụ hai nhu cầu: **báo cáo vận chuyển** và **quản lý danh mục sản phẩm**. Toàn bộ truy vấn nằm trong file `adventureworks_queries.sql`, kèm chú thích giải thích cách tiếp cận.

## Mục tiêu

- Lấy danh sách khu vực khách hàng để lập báo cáo vận chuyển.
- Xác định nhóm sản phẩm nặng nhất để theo dõi chi phí vận chuyển.
- Lọc danh mục sản phẩm theo màu, kích thước và quy tắc đặt mã sản phẩm.
- Tìm các sản phẩm chưa từng phát sinh đơn hàng để rà soát danh mục.

## Dữ liệu

- **Database:** AdventureWorksLT
- **Schema:** `SalesLT`

| Bảng | Mô tả | 
|------|-------|
| `SalesLT.Address` | Địa chỉ khách hàng (City, StateProvince, ...) | 
| `SalesLT.Product` | Danh mục sản phẩm | 
| `SalesLT.SalesOrderDetail` | Chi tiết đơn hàng (sản phẩm đã được đặt) | 

## Các truy vấn

### Nhóm 1: Báo cáo vận chuyển

| Mã | Mục đích | Kỹ thuật chính | Kết quả |
|----|----------|----------------|---------|
| 1.1 | Danh sách các thành phố/bang của khách hàng, không trùng lặp, sắp xếp `StateProvince` tăng dần và `City` giảm dần | `SELECT DISTINCT`, `ORDER BY ... ASC/DESC` | Có 2 cách viết (đổi thứ tự cột) |
| 1.2 | Tên và trọng lượng của 10% sản phẩm nặng nhất | `TOP 10 PERCENT`, `ORDER BY Weight DESC` | 30 dòng |

### Nhóm 2: Quản lý danh mục sản phẩm

| Mã | Mục đích | Kỹ thuật chính | Kết quả |
|----|----------|----------------|---------|
| 2.1 | Sản phẩm màu Black/Red/White và size S/M | `WHERE ... IN (...) AND ... IN (...)` | – |
| 2.2 | Sản phẩm có mã bắt đầu bằng `BK-`, ký tự thứ 4 khác `T`, kết thúc bằng `-` + 2 chữ số, và (màu Black/Red/White hoặc size S/M) | `LIKE`, `NOT LIKE`, wildcard `_`, `[0-9]`, `[^T]` | 50 dòng |
| 2.3 | Sản phẩm có tên chứa "HL " hoặc "Mountain", mã từ 8 ký tự trở lên và chưa từng được đặt hàng | `LIKE`, `NOT IN` + subquery | 39 dòng |

## Cách tiếp cận

**1.1 – Danh sách khu vực:** `DISTINCT` loại các dòng trùng giá trị trên toàn bộ cột trong `SELECT`, sau đó sắp xếp theo yêu cầu.

**1.2 – Sản phẩm nặng nhất:** sắp xếp `Weight` giảm dần rồi lấy `TOP 10 PERCENT`. Với 295 sản phẩm, kết quả là 30 dòng.

**2.2 – Lọc theo mã sản phẩm:** có hai cách viết cho cùng một kết quả.

- *Cách 1:* tách từng điều kiện bằng nhiều `LIKE`
  - `LIKE 'BK-%'`: bắt đầu bằng `BK-`
  - `NOT LIKE '___T%'`: ký tự thứ 4 khác `T`
  - `LIKE '%-[0-9][0-9]'`: kết thúc bằng `-` và 2 chữ số
- *Cách 2:* gộp thành một pattern: `LIKE 'BK-[^T]%-[0-9][0-9]'`

Điều kiện `( Color IN (...) OR Size IN (...) )` cần đặt trong ngoặc để `OR` không làm sai logic của các điều kiện `AND` phía trước.

**2.3 – Sản phẩm chưa từng được đặt hàng:**

1. `SalesLT.Product` có 295 sản phẩm.
2. `SELECT DISTINCT ProductID FROM SalesLT.SalesOrderDetail` cho 142 sản phẩm đã được đặt.
3. Vậy có 153 sản phẩm chưa được đặt, lọc bằng `ProductID NOT IN (subquery)`.
4. Kết hợp điều kiện tên (`LIKE '%HL %' OR LIKE '%Mountain%'`) và độ dài mã (`LIKE '________%'`, tức ít nhất 8 ký tự) để ra 39 sản phẩm.

## Cú pháp sử dụng

| Cú pháp | Ý nghĩa |
|---------|---------|
| `SELECT DISTINCT` | Loại bỏ dòng trùng lặp |
| `TOP N` / `TOP N PERCENT` | Giới hạn số dòng trả về |
| `ORDER BY ... ASC/DESC` | Sắp xếp tăng/giảm dần |
| `IN (...)` | Khớp một trong các giá trị trong danh sách |
| `LIKE`, `NOT LIKE` | So khớp chuỗi theo pattern |
| `%` | Chuỗi ký tự bất kỳ |
| `_` | Đúng một ký tự |
| `[0-9]` / `[^T]` | Một ký tự trong khoảng / một ký tự khác `T` |
| `NOT IN (subquery)` | Loại trừ các giá trị có trong truy vấn con |


## Cấu trúc thư mục

```
.
├── adventureworks_queries.sql   # Toàn bộ truy vấn kèm chú thích
└── README.md
```
