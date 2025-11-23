-- 校园二手交易平台数据库表结构设计

-- 1. 用户表 (users)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    avatar_url TEXT,
    bio TEXT,
    campus VARCHAR(100),
    reputation_score INTEGER DEFAULT 0,
    transaction_count INTEGER DEFAULT 0,
    is_verified BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    last_login TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) DEFAULT 'active' -- active, suspended, banned
);

-- 2. 商品分类表 (categories)
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(50) NOT NULL UNIQUE,
    slug VARCHAR(50) NOT NULL UNIQUE,
    icon TEXT,
    parent_id UUID REFERENCES categories(id),
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. 商品表 (products)
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    category_id UUID REFERENCES categories(id),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    original_price DECIMAL(10, 2),
    condition VARCHAR(20) NOT NULL, -- new, like_new, good, fair, poor
    location VARCHAR(100),
    status VARCHAR(20) DEFAULT 'active', -- active, sold, removed, pending
    views INTEGER DEFAULT 0,
    likes INTEGER DEFAULT 0,
    is_negotiable BOOLEAN DEFAULT false,
    is_shipping_available BOOLEAN DEFAULT false,
    shipping_fee DECIMAL(10, 2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    sold_at TIMESTAMP WITH TIME ZONE
);

-- 4. 商品图片表 (product_images)
CREATE TABLE product_images (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    is_primary BOOLEAN DEFAULT false,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. 收藏表 (favorites)
CREATE TABLE favorites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, product_id)
);

-- 6. 消息表 (messages)
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL,
    sender_id UUID NOT NULL REFERENCES users(id),
    receiver_id UUID NOT NULL REFERENCES users(id),
    product_id UUID REFERENCES products(id) ON DELETE SET NULL,
    content TEXT NOT NULL,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. 交易记录表 (transactions)
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES products(id),
    seller_id UUID NOT NULL REFERENCES users(id),
    buyer_id UUID NOT NULL REFERENCES users(id),
    transaction_type VARCHAR(20) NOT NULL, -- offline, online
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending', -- pending, completed, cancelled, disputed
    meeting_location TEXT,
    meeting_time TIMESTAMP WITH TIME ZONE,
    payment_method VARCHAR(50),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE
);

-- 8. 评价表 (reviews)
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id),
    reviewer_id UUID NOT NULL REFERENCES users(id),
    reviewee_id UUID NOT NULL REFERENCES users(id),
    product_id UUID NOT NULL REFERENCES products(id),
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 9. 举报表 (reports)
CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    reporter_id UUID NOT NULL REFERENCES users(id),
    report_type VARCHAR(50) NOT NULL, -- product, user, message
    report_target_id UUID NOT NULL,
    reason VARCHAR(255) NOT NULL,
    details TEXT,
    status VARCHAR(20) DEFAULT 'pending', -- pending, reviewed, resolved, rejected
    admin_id UUID REFERENCES users(id),
    admin_comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引以提高查询性能
CREATE INDEX idx_products_user_id ON products(user_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_created_at ON products(created_at DESC);
CREATE INDEX idx_product_images_product_id ON product_images(product_id);
CREATE INDEX idx_favorites_user_id ON favorites(user_id);
CREATE INDEX idx_favorites_product_id ON favorites(product_id);
CREATE INDEX idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX idx_messages_sender_id ON messages(sender_id);
CREATE INDEX idx_messages_receiver_id ON messages(receiver_id);
CREATE INDEX idx_transactions_seller_id ON transactions(seller_id);
CREATE INDEX idx_transactions_buyer_id ON transactions(buyer_id);
CREATE INDEX idx_reviews_reviewer_id ON reviews(reviewer_id);
CREATE INDEX idx_reviews_reviewee_id ON reviews(reviewee_id);

-- 插入初始分类数据
INSERT INTO categories (name, slug, icon, parent_id, sort_order) VALUES
('电子产品', 'electronics', 'fa-laptop', NULL, 1),
('手机', 'phones', 'fa-mobile', (SELECT id FROM categories WHERE slug = 'electronics'), 1),
('电脑', 'computers', 'fa-desktop', (SELECT id FROM categories WHERE slug = 'electronics'), 2),
('平板', 'tablets', 'fa-tablet', (SELECT id FROM categories WHERE slug = 'electronics'), 3),
('耳机音响', 'audio', 'fa-headphones', (SELECT id FROM categories WHERE slug = 'electronics'), 4),
('其他数码', 'other-electronics', 'fa-microchip', (SELECT id FROM categories WHERE slug = 'electronics'), 5),
('图书文具', 'books-stationery', 'fa-book', NULL, 2),
('教材教辅', 'textbooks', 'fa-graduation-cap', (SELECT id FROM categories WHERE slug = 'books-stationery'), 1),
('课外书籍', 'books', 'fa-book', (SELECT id FROM categories WHERE slug = 'books-stationery'), 2),
('文具用品', 'stationery', 'fa-pencil', (SELECT id FROM categories WHERE slug = 'books-stationery'), 3),
('体育用品', 'sports', 'fa-futbol-o', NULL, 3),
('运动器材', 'equipment', 'fa-bicycle', (SELECT id FROM categories WHERE slug = 'sports'), 1),
('运动服装', 'clothing', 'fa-futbol-o', (SELECT id FROM categories WHERE slug = 'sports'), 2),
('乐器', 'musical-instruments', 'fa-music', NULL, 4),
('生活用品', 'daily-supplies', 'fa-home', NULL, 5),
('服装鞋包', 'clothing-shoes', 'fa-shopping-bag', NULL, 6),
('美妆护肤', 'beauty', 'fa-heart', NULL, 7),
('其他物品', 'other', 'fa-ellipsis-h', NULL, 8);

