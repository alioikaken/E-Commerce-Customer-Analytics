-- Шаг 3. Ограничения целостности и индексы (запускать после загрузки данных)

-- Уникальность
ALTER TABLE registration_sources ADD CONSTRAINT uq_source_name  UNIQUE (source_name);
ALTER TABLE customer_segments    ADD CONSTRAINT uq_segment_name UNIQUE (segment_name);
ALTER TABLE customers            ADD CONSTRAINT uq_email        UNIQUE (email);
ALTER TABLE categories           ADD CONSTRAINT uq_category     UNIQUE (category_name);
ALTER TABLE coupons              ADD CONSTRAINT uq_coupon_code  UNIQUE (coupon_code);

-- Внешние ключи
ALTER TABLE customers ADD CONSTRAINT fk_cust_source  FOREIGN KEY (source_id)  REFERENCES registration_sources(source_id);
ALTER TABLE customers ADD CONSTRAINT fk_cust_segment FOREIGN KEY (segment_id) REFERENCES customer_segments(segment_id);
ALTER TABLE customer_addresses ADD CONSTRAINT fk_addr_cust FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE;
ALTER TABLE products  ADD CONSTRAINT fk_prod_cat    FOREIGN KEY (category_id) REFERENCES categories(category_id);
ALTER TABLE coupons   ADD CONSTRAINT fk_coupon_disc FOREIGN KEY (discount_id) REFERENCES discounts(discount_id);
ALTER TABLE orders    ADD CONSTRAINT fk_order_cust   FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE orders    ADD CONSTRAINT fk_order_addr   FOREIGN KEY (address_id)  REFERENCES customer_addresses(address_id);
ALTER TABLE orders    ADD CONSTRAINT fk_order_coupon FOREIGN KEY (coupon_id)   REFERENCES coupons(coupon_id);
ALTER TABLE order_items ADD CONSTRAINT fk_item_order FOREIGN KEY (order_id)   REFERENCES orders(order_id) ON DELETE CASCADE;
ALTER TABLE order_items ADD CONSTRAINT fk_item_prod  FOREIGN KEY (product_id) REFERENCES products(product_id);
ALTER TABLE payments  ADD CONSTRAINT fk_pay_order    FOREIGN KEY (order_id)    REFERENCES orders(order_id) ON DELETE CASCADE;
ALTER TABLE reviews   ADD CONSTRAINT fk_rev_cust     FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE;
ALTER TABLE reviews   ADD CONSTRAINT fk_rev_prod     FOREIGN KEY (product_id)  REFERENCES products(product_id);
ALTER TABLE reviews   ADD CONSTRAINT fk_rev_order    FOREIGN KEY (order_id)    REFERENCES orders(order_id) ON DELETE CASCADE;
ALTER TABLE returns   ADD CONSTRAINT fk_ret_order    FOREIGN KEY (order_id)    REFERENCES orders(order_id) ON DELETE CASCADE;
ALTER TABLE return_items ADD CONSTRAINT fk_ri_return FOREIGN KEY (return_id)     REFERENCES returns(return_id) ON DELETE CASCADE;
ALTER TABLE return_items ADD CONSTRAINT fk_ri_item   FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id) ON DELETE CASCADE;
ALTER TABLE customer_activity ADD CONSTRAINT fk_act_cust FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE;
ALTER TABLE customer_activity ADD CONSTRAINT fk_act_prod FOREIGN KEY (product_id)  REFERENCES products(product_id);

-- Проверки значений
ALTER TABLE customers   ADD CONSTRAINT chk_gender   CHECK (gender IN ('M','F'));
ALTER TABLE products    ADD CONSTRAINT chk_price    CHECK (price > 0 AND cost > 0);
ALTER TABLE discounts   ADD CONSTRAINT chk_disc     CHECK (discount_type IN ('percent','fixed') AND discount_value > 0 AND end_date >= start_date);
ALTER TABLE orders      ADD CONSTRAINT chk_status   CHECK (status IN ('delivered','shipped','processing','cancelled'));
ALTER TABLE orders      ADD CONSTRAINT chk_amounts  CHECK (discount_amount >= 0 AND total_amount = subtotal_amount - discount_amount);
ALTER TABLE order_items ADD CONSTRAINT chk_qty      CHECK (quantity > 0 AND unit_price > 0);
ALTER TABLE payments    ADD CONSTRAINT chk_pay      CHECK (status IN ('paid','pending','cancelled'));
ALTER TABLE reviews     ADD CONSTRAINT chk_rating   CHECK (rating BETWEEN 1 AND 5);
ALTER TABLE returns     ADD CONSTRAINT chk_ret      CHECK (status IN ('approved','rejected') AND refund_amount >= 0);
ALTER TABLE return_items ADD CONSTRAINT chk_ri_qty  CHECK (quantity > 0);
ALTER TABLE customer_activity ADD CONSTRAINT chk_act CHECK (activity_type IN ('login','view','add_to_cart','wishlist'));

-- Индексы для аналитики
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date     ON orders(order_date);
CREATE INDEX idx_items_order     ON order_items(order_id);
CREATE INDEX idx_items_product   ON order_items(product_id);
CREATE INDEX idx_activity_cust   ON customer_activity(customer_id, activity_date);
