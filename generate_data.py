"""Generates a realistic synthetic e-commerce dataset -> CSVs in ./data (seeded, reproducible)."""
import csv, random, datetime as dt
random.seed(42)
cities = ["Mumbai","Delhi","Bengaluru","Hyderabad","Chennai","Pune","Kolkata","Ahmedabad","Jaipur","Imphal"]
city_w = [18,17,16,10,9,8,7,6,5,4]
cats = {"Electronics":(2000,30000,.22),"Fashion":(400,4000,.45),"Home & Kitchen":(500,8000,.35),
        "Beauty":(200,2500,.50),"Books":(150,900,.30),"Sports":(500,6000,.38)}
pay = ["UPI","Credit Card","Debit Card","Cash on Delivery","Net Banking"]
pay_w = [40,20,15,18,7]

products=[]; pid=1
for c,(lo,hi,m) in cats.items():
    for i in range(1,8):
        price=round(random.uniform(lo,hi),-1)
        products.append((pid,f"{c.split()[0]} Item {i}",c,price,round(price*(1-m),2))); pid+=1

start,end=dt.date(2025,1,1),dt.date(2026,6,30)
customers=[]
for i in range(1,601):
    signup=start+dt.timedelta(days=random.randint(0,500))
    customers.append((i,f"Customer {i}",random.choices(cities,city_w)[0],signup.isoformat()))

orders=[];items=[];oid=1;iid=1
month_boost={10:1.6,11:1.8,12:1.5,1:1.1}   # festive-season seasonality
for cid,_,_,su in customers:
    su=dt.date.fromisoformat(su)
    n=max(0,int(random.expovariate(1/5)))        # some customers order a lot, some never
    churn_after=su+dt.timedelta(days=random.randint(30,500))
    for _ in range(n):
        d=su+dt.timedelta(days=random.randint(0,(end-su).days))
        if d>churn_after and random.random()<.7: continue
        if random.random()>min(1,month_boost.get(d.month,1)/1.8)+.25: continue
        status=random.choices(["Delivered","Cancelled","Returned"],[88,7,5])[0]
        orders.append((oid,cid,d.isoformat(),d.strftime("%Y-%m"),status,random.choices(pay,pay_w)[0]))
        for p in random.sample(products,random.choices([1,2,3,4],[50,30,15,5])[0]):
            items.append((iid,oid,p[0],random.randint(1,3),random.choice([0,0,0,5,10,15,20])));iid+=1
        oid+=1

def w(name,hdr,rows):
    with open(f"data/{name}.csv","w",newline="") as f:
        cw=csv.writer(f);cw.writerow(hdr);cw.writerows(rows)
w("customers",["customer_id","customer_name","city","signup_date"],customers)
w("products",["product_id","product_name","category","price","cost"],products)
w("orders",["order_id","customer_id","order_date","order_month","status","payment_method"],orders)
w("order_items",["order_item_id","order_id","product_id","quantity","discount_pct"],items)
print(len(customers),"customers",len(products),"products",len(orders),"orders",len(items),"items")
