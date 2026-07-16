drop table if exists supplychain;

create table supplychain (
Type varchar(20),
"Days_for_shipping_(real)" int ,
"Days_for_shipment_(scheduled)" int,
Delivery_Status varchar(20),
Late_delivery_risk numeric,
Category_Name varchar(20),
Customer_Country varchar(20),
Customer_Id varchar(20),
Customer_Segment varchar(20),
Market varchar(20),
Order_Country varchar(20),
"order_date_(DateOrders)" timestamp,
Order_Id varchar(20),
Order_Item_Quantity numeric,
Sales numeric(10,2),
Order_Item_Total numeric(10,2),
Order_Profit_Per_Order numeric(10,2),
Order_Region varchar(20),
Order_State varchar(20),
Order_Status varchar(20),
Product_Category_Id varchar(20),
Product_Name varchar(20),
Product_Price numeric(10,2),
"shipping_date_(DateOrders)" varchar(20),
Shipping_Mode varchar(20)
);

---Top Selling Products but Negative Margin
create view Products as (
select product_category_id,product_name,sum(sales)as total_sales,sum(order_profit_per_order) as total_profits,
ROUND((SUM(order_profit_per_order) / SUM(sales)) * 100, 2) AS profit_margin_percentage
from supplychain
group by product_category_id,product_name
having sum(order_profit_per_order) < 0
order by total_profits ASC);

---Most Late Deliveries by Shipment Mode
create view Deliveries as (
with late_deliveries as (
select shipping_mode,"Days_for_shipping_(real)","Days_for_shipment_(scheduled)" from supplychain
where "Days_for_shipping_(real)" > "Days_for_shipment_(scheduled)")
select shipping_mode,count(*)as no_of_late_deliveries from late_deliveries 
group by shipping_mode
order by no_of_late_deliveries desc);

---Most Ordered Items
create view Orders as(
with top_order_products as (
select product_category_id,product_name,sum(order_item_quantity)as order_values
from supplychain
group by product_category_id,product_name order by order_values desc)
select product_category_id,product_name,order_values from top_order_products);

select * from orders;

---Most Revenue Genarates Customer Segment
create view Customers as (
select customer_segment,sum(order_profit_per_order) as profits,sum(sales) as total_sales,
round(sum(order_profit_per_order)/sum(sales)*100,2) as precentage
from supplychain
group by customer_segment order by precentage desc);

---Highest Sales by Month
create view sales_by_month as (
select EXTRACT(month from "order_date_(DateOrders)")as month,sum(sales) as sales
from supplychain
group by EXTRACT(month from "order_date_(DateOrders)")
order by month);

---Highest Late Delivery risk by Region
create view risk_delivery as (
with risk_region as (
select order_region,count(*) as total_orders,sum(late_delivery_risk) as no_of_late
from supplychain
group by order_region
order by no_of_late desc)
select order_region,total_orders,no_of_late,
round((no_of_late::numeric / total_orders::numeric) * 100,2) as average
from risk_region
order by average DESC);

select * from sales_by_month;





