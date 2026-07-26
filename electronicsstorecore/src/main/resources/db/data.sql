-- =============================================================================
-- Electronics Store – Seed Data
-- MySQL 8.0+  |  Safe to re-run (INSERT IGNORE / ON DUPLICATE KEY UPDATE)
-- Generated  : 2024
-- =============================================================================
-- Execution order mirrors FK dependency: brands → categories → products →
--   inventory → customers → reviews → coupons
-- =============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =============================================================================
-- 1. BRANDS (10 brands)
-- =============================================================================
INSERT INTO `brands`
    (`id`, `name`, `slug`, `logo_url`, `description`, `country`, `active`)
VALUES
(1,  'Apple',   'apple',   'https://upload.wikimedia.org/wikipedia/commons/f/fa/Apple_logo_black.svg',
 'Apple Inc. designs, manufactures, and markets smartphones, personal computers, tablets, wearables, and accessories, and sells a variety of related services.',
 'USA', 1),

(2,  'Samsung', 'samsung', 'https://upload.wikimedia.org/wikipedia/commons/2/24/Samsung_Logo.svg',
 'Samsung Electronics Co., Ltd. is a South Korean multinational semiconductor and electronics corporation. Samsung is one of the largest technology companies in the world.',
 'South Korea', 1),

(3,  'Sony',    'sony',    'https://upload.wikimedia.org/wikipedia/commons/c/ca/Sony_logo.svg',
 'Sony Group Corporation is a Japanese multinational conglomerate corporation headquartered in Minato, Tokyo. Sony''s principal business operations include electronics, gaming, entertainment and financial services.',
 'Japan', 1),

(4,  'HP',      'hp',      'https://upload.wikimedia.org/wikipedia/commons/a/ad/HP_logo_2012.svg',
 'HP Inc. is an American multinational information technology company. It develops personal computers, printers, and related supplies, as well as 3D printing solutions.',
 'USA', 1),

(5,  'Dell',    'dell',    'https://upload.wikimedia.org/wikipedia/commons/4/48/Dell_Logo.svg',
 'Dell Technologies Inc. is an American multinational technology company that designs, develops, sells, repairs, and supports computers and related products and services.',
 'USA', 1),

(6,  'Lenovo',  'lenovo',  'https://upload.wikimedia.org/wikipedia/commons/b/b8/Lenovo_logo_2015.svg',
 'Lenovo Group Limited is a Chinese multinational technology company specialising in designing, manufacturing, and marketing consumer electronics, personal computers, software, business solutions, and related services.',
 'China', 1),

(7,  'ASUS',    'asus',    'https://upload.wikimedia.org/wikipedia/commons/2/2e/ASUS_Logo.svg',
 'ASUSTeK Computer Inc. is a Taiwanese multinational computer and phone hardware and electronics manufacturer. ASUS is the world''s 5th-largest PC vendor by unit sales.',
 'Taiwan', 1),

(8,  'Acer',    'acer',    'https://upload.wikimedia.org/wikipedia/commons/0/00/Acer_2011.svg',
 'Acer Inc. is a Taiwanese multinational hardware and electronics corporation specialising in advanced electronics technology, headquartered in Xizhi, New Taipei City.',
 'Taiwan', 1),

(9,  'OnePlus', 'oneplus', 'https://upload.wikimedia.org/wikipedia/commons/8/80/OnePlus_logo.svg',
 'OnePlus Technology (Shenzhen) Co., Ltd. is a Chinese consumer electronics manufacturer founded in December 2013. OnePlus creates smartphones that offer premium features at competitive prices.',
 'China', 1),

(10, 'boAt',    'boat',    'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=100',
 'Imagine Marketing Private Limited, operating under the brand name boAt, is an Indian consumer electronics brand that markets earphones, headphones, speakers, travel chargers, and premium rugged cables.',
 'India', 1)

ON DUPLICATE KEY UPDATE
    `name`        = VALUES(`name`),
    `description` = VALUES(`description`),
    `active`      = VALUES(`active`);

-- =============================================================================
-- 2. CATEGORIES
--    IDs 1-8  : Top-level
--    IDs 9-30 : Subcategories
-- =============================================================================
INSERT INTO `categories`
    (`id`, `name`, `slug`, `description`, `image_url`, `parent_category_id`, `sort_order`, `active`)
VALUES
-- Top-level
(1,  'Laptops',         'laptops',        'All types of laptops from ultrabooks to gaming powerhouses.',
     'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600', NULL, 1, 1),
(2,  'Mobiles',         'mobiles',        'Latest smartphones from all major brands.',
     'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=600', NULL, 2, 1),
(3,  'Headphones',      'headphones',     'Premium audio equipment for every lifestyle.',
     'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600', NULL, 3, 1),
(4,  'Gaming',          'gaming',         'Gaming consoles, accessories, and peripherals.',
     'https://images.unsplash.com/photo-1606813907291-d86efa9b94db?w=600', NULL, 4, 1),
(5,  'Cameras',         'cameras',        'DSLR, mirrorless, and point-and-shoot cameras.',
     'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600', NULL, 5, 1),
(6,  'TVs & Displays',  'tvs',            'Smart TVs, OLED panels, and computer monitors.',
     'https://images.unsplash.com/photo-1593359677879-a4bb92f4834c?w=600', NULL, 6, 1),
(7,  'Accessories',     'accessories',    'Cases, chargers, cables, and all kinds of tech accessories.',
     'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=600', NULL, 7, 1),
(8,  'Smartwatches',    'smartwatches',   'Smart wearables and fitness trackers.',
     'https://images.unsplash.com/photo-1434493789847-2f02dc6ca35d?w=600', NULL, 8, 1),

-- Subcategories of Laptops (parent_id=1)
(9,  'Gaming Laptops',  'gaming-laptops',  'High-performance laptops built for gaming.',
     'https://images.unsplash.com/photo-1593642702821-c8da6771f0c6?w=600', 1, 1, 1),
(10, 'Ultrabooks',      'ultrabooks',      'Thin, light, and powerful ultrabook laptops.',
     'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600', 1, 2, 1),
(11, 'Business Laptops','business-laptops','Reliable laptops designed for professionals and enterprise use.',
     'https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=600', 1, 3, 1),

-- Subcategories of Mobiles (parent_id=2)
(12, 'Android',         'android-phones',  'Latest Android smartphones from leading manufacturers.',
     'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=600', 2, 1, 1),
(13, 'iPhone',          'iphone',          'All Apple iPhone models.',
     'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=600', 2, 2, 1),
(14, 'Feature Phones',  'feature-phones',  'Affordable and reliable feature phones.',
     NULL, 2, 3, 1),

-- Subcategories of Headphones (parent_id=3)
(15, 'Over-Ear',        'over-ear',        'Full-size over-ear headphones for immersive audio.',
     'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600', 3, 1, 1),
(16, 'In-Ear',          'in-ear',          'Compact in-ear monitors and earphones.',
     'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=600', 3, 2, 1),
(17, 'True Wireless',   'true-wireless',   'Truly wireless earbuds with no cables.',
     'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=600', 3, 3, 1),

-- Subcategories of Gaming (parent_id=4)
(18, 'Gaming Consoles', 'gaming-consoles', 'Sony PlayStation, Microsoft Xbox, and Nintendo gaming consoles.',
     'https://images.unsplash.com/photo-1606813907291-d86efa9b94db?w=600', 4, 1, 1),
(19, 'Gaming Accessories','gaming-accessories','Controllers, gaming mice, keyboards, and headsets.',
     NULL, 4, 2, 1),

-- Subcategories of Cameras (parent_id=5)
(20, 'DSLR',            'dslr',            'Digital single-lens reflex cameras.',
     NULL, 5, 1, 1),
(21, 'Mirrorless',      'mirrorless',      'Compact yet powerful mirrorless camera systems.',
     'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600', 5, 2, 1),
(22, 'Point & Shoot',   'point-and-shoot', 'Easy-to-use compact cameras.',
     NULL, 5, 3, 1),

-- Subcategories of TVs & Displays (parent_id=6)
(23, 'Smart TVs',       'smart-tvs',       'Internet-connected smart televisions.',
     'https://images.unsplash.com/photo-1593359677879-a4bb92f4834c?w=600', 6, 1, 1),
(24, 'OLED',            'oled-tvs',        'OLED televisions with perfect blacks and vibrant colours.',
     NULL, 6, 2, 1),
(25, '4K TVs',          '4k-tvs',          '4K Ultra HD televisions.',
     NULL, 6, 3, 1),

-- Subcategories of Accessories (parent_id=7)
(26, 'Cases',           'cases',           'Protective cases and covers for your devices.',
     NULL, 7, 1, 1),
(27, 'Chargers',        'chargers',        'Fast chargers, wireless chargers, and power banks.',
     NULL, 7, 2, 1),
(28, 'Cables',          'cables',          'USB cables, HDMI cables, and more.',
     NULL, 7, 3, 1)

ON DUPLICATE KEY UPDATE
    `name`               = VALUES(`name`),
    `description`        = VALUES(`description`),
    `parent_category_id` = VALUES(`parent_category_id`),
    `sort_order`         = VALUES(`sort_order`),
    `active`             = VALUES(`active`);

-- =============================================================================
-- 3. PRODUCTS (20 products with complete data)
-- =============================================================================
INSERT INTO `products`
(`id`, `name`, `slug`, `sku`, `description`, `short_description`,
 `brand_id`, `category_id`, `regular_price`, `sale_price`, `discount_percent`,
 `main_image_url`, `specifications`,
 `ram`, `storage`, `processor`, `screen_size`, `color`, `connectivity`, `weight`,
 `featured`, `active`, `total_ratings`, `average_rating`)
VALUES

-- ─── 1. Apple MacBook Pro 16 M3 Pro ──────────────────────────────────────────
(1,
 'Apple MacBook Pro 16" M3 Pro',
 'apple-macbook-pro-16-m3-pro',
 'APPL-MBP16-M3',
 'The Apple MacBook Pro 16" with M3 Pro chip delivers groundbreaking performance for demanding professional workflows. Featuring a stunning Liquid Retina XDR display, up to 18 hours of battery life, and the industry-leading Apple Silicon architecture, this is the ultimate laptop for creators, developers, and professionals.',
 'Apple M3 Pro chip | 18GB RAM | 512GB SSD | 16.2" Liquid Retina XDR | 18-hr battery',
 1, 1, 249900.00, 234999.00, 6,
 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800',
 '{"display":"16.2-inch Liquid Retina XDR, 3456x2234, ProMotion 120Hz","processor":"Apple M3 Pro (11-core CPU, 14-core GPU)","ram":"18 GB unified memory","storage":"512 GB SSD","battery":"Up to 18 hours","os":"macOS Sonoma","ports":"3x Thunderbolt 4, HDMI, SDXC, MagSafe 3","camera":"1080p FaceTime HD","audio":"Six-speaker sound system with Spatial Audio","weight":"2.14 kg","dimensions":"35.57 x 24.81 x 1.68 cm","color":"Space Black","warranty":"1 Year Apple Limited Warranty"}',
 '18 GB', '512 GB SSD', 'Apple M3 Pro (11-core)', '16.2 inch', 'Space Black',
 'Wi-Fi 6E, Bluetooth 5.3, Thunderbolt 4', '2.14 kg',
 1, 1, 284, 4.80),

-- ─── 2. Samsung Galaxy S24 Ultra ─────────────────────────────────────────────
(2,
 'Samsung Galaxy S24 Ultra',
 'samsung-galaxy-s24-ultra',
 'SAMS-S24U-256',
 'The Samsung Galaxy S24 Ultra is Samsung''s ultimate flagship, featuring the integrated S Pen, a titanium frame, a 200MP camera system, and Galaxy AI. With a massive 5000 mAh battery and 45W fast charging, it''s built to keep up with your most demanding days.',
 '200MP Camera | S Pen | Snapdragon 8 Gen 3 | 12GB RAM | 256GB | 5000mAh',
 2, 12, 134999.00, 119999.00, 11,
 'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=800',
 '{"display":"6.8-inch QHD+ Dynamic AMOLED 2X, 120Hz, 2600 nits","processor":"Snapdragon 8 Gen 3 for Galaxy","ram":"12 GB","storage":"256 GB","battery":"5000 mAh, 45W wired, 15W wireless","os":"Android 14, One UI 6.1","camera_main":"200MP + 12MP ultrawide + 10MP 3x + 50MP 5x","camera_front":"12MP","sPen":"Integrated S Pen","network":"5G, LTE","color":"Titanium Black","warranty":"1 Year Samsung Warranty"}',
 '12 GB', '256 GB', 'Snapdragon 8 Gen 3', '6.8 inch', 'Titanium Black',
 '5G, Wi-Fi 6E, Bluetooth 5.3, NFC', '232 g',
 1, 1, 512, 4.70),

-- ─── 3. Sony WH-1000XM5 ──────────────────────────────────────────────────────
(3,
 'Sony WH-1000XM5 Wireless Noise Cancelling Headphones',
 'sony-wh-1000xm5-wireless-noise-cancelling',
 'SONY-WH1000XM5',
 'The Sony WH-1000XM5 headphones feature industry-leading noise cancellation powered by two processors and eight microphones. With 30-hour battery life, multipoint connection, and premium 40mm drivers, these are the benchmark for wireless over-ear headphones.',
 'Industry-leading ANC | 30-hr battery | Hi-Res Audio | Multipoint | 40mm drivers',
 3, 15, 34990.00, 29999.00, 14,
 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
 '{"driver":"40mm, dome type","frequency":"4 Hz – 40,000 Hz","anc":"Industry-leading with 8 microphones and 2 processors","battery":"30 hours (ANC on), 40 hours (ANC off)","charging":"USB-C, 3 min charge = 3 hrs playback","connectivity":"Bluetooth 5.2, 3.5mm jack","codecs":"LDAC, AAC, SBC","multipoint":"Yes - 2 devices","weight":"250 g","folds":"No fold","color":"Black","warranty":"1 Year Sony Warranty"}',
 NULL, NULL, NULL, NULL, 'Black',
 'Bluetooth 5.2, NFC', '250 g',
 1, 1, 398, 4.60),

-- ─── 4. Dell XPS 15 ──────────────────────────────────────────────────────────
(4,
 'Dell XPS 15 (9530) Intel Core i7',
 'dell-xps-15-9530-i7',
 'DELL-XPS15-I7',
 'The Dell XPS 15 combines stunning OLED display technology with powerful Intel Core i7 13th Gen performance in an incredibly thin and light chassis. Ideal for creative professionals who need colour accuracy and raw compute power.',
 'Intel Core i7-13700H | 16GB DDR5 | 512GB SSD | 15.6" OLED 3.5K | NVIDIA RTX 4060',
 5, 1, 189999.00, 174999.00, 8,
 'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=800',
 '{"display":"15.6-inch OLED, 3456x2160, 60Hz, 100% DCI-P3","processor":"Intel Core i7-13700H (14-core)","ram":"16 GB DDR5 4800MHz","storage":"512 GB NVMe SSD","gpu":"NVIDIA GeForce RTX 4060 8GB","battery":"86 Whr, up to 13 hours","os":"Windows 11 Home","ports":"2x Thunderbolt 4, USB-A 3.2, SD card, 3.5mm","camera":"720p","weight":"1.86 kg","color":"Platinum Silver","warranty":"1 Year Dell Premium Support"}',
 '16 GB', '512 GB NVMe SSD', 'Intel Core i7-13700H', '15.6 inch', 'Platinum Silver',
 'Wi-Fi 6E, Bluetooth 5.3, Thunderbolt 4', '1.86 kg',
 0, 1, 176, 4.50),

-- ─── 5. ASUS ROG Strix G16 ───────────────────────────────────────────────────
(5,
 'ASUS ROG Strix G16 Gaming Laptop (2024)',
 'asus-rog-strix-g16-gaming-2024',
 'ASUS-ROG-G16',
 'The ASUS ROG Strix G16 is a powerhouse gaming laptop featuring the latest Intel Core i9 processor and NVIDIA GeForce RTX 4070 GPU. With a 240Hz QHD display, MUX Switch, and ROG''s advanced thermal solution, it delivers elite gaming performance.',
 'Intel Core i9-14900HX | RTX 4070 | 16GB RAM | 1TB SSD | 240Hz QHD display',
 7, 9, 149990.00, 134999.00, 10,
 'https://images.unsplash.com/photo-1593642702821-c8da6771f0c6?w=800',
 '{"display":"16-inch QHD+ 2560x1600, 240Hz, IPS","processor":"Intel Core i9-14900HX (24-core)","ram":"16 GB DDR5 5600MHz","storage":"1 TB PCIe 4.0 NVMe SSD","gpu":"NVIDIA GeForce RTX 4070 8GB GDDR6","battery":"90 Whr, up to 10 hours (idle)","os":"Windows 11 Home","cooling":"ROG Intelligent Cooling with liquid metal","rgb":"ROG Aura Sync per-key RGB","ports":"Thunderbolt 4, USB-C, 3x USB-A, HDMI 2.1, RJ45","weight":"2.5 kg","color":"Eclipse Gray","warranty":"2 Year ASUS Warranty"}',
 '16 GB', '1 TB SSD', 'Intel Core i9-14900HX', '16 inch', 'Eclipse Gray',
 'Wi-Fi 6E, Bluetooth 5.3, Thunderbolt 4', '2.5 kg',
 1, 1, 221, 4.75),

-- ─── 6. iPhone 15 Pro Max ────────────────────────────────────────────────────
(6,
 'Apple iPhone 15 Pro Max 256GB',
 'apple-iphone-15-pro-max-256gb',
 'APPL-IP15PM-256',
 'The iPhone 15 Pro Max features the powerful A17 Pro chip with a 6-core GPU, a titanium design, and the most advanced iPhone camera system ever. With USB-C, Action Button, and a 5x optical zoom, it represents the pinnacle of smartphone engineering.',
 'A17 Pro chip | 48MP camera system | 5x optical zoom | Titanium | USB-C',
 1, 13, 159900.00, 149900.00, 6,
 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=800',
 '{"display":"6.7-inch Super Retina XDR OLED, 2796x1290, ProMotion 120Hz","processor":"Apple A17 Pro (6-core CPU, 6-core GPU)","storage":"256 GB","battery":"4422 mAh, up to 29 hours video playback","camera_main":"48MP Fusion + 12MP ultrawide + 12MP 5x telephoto","camera_front":"12MP TrueDepth","os":"iOS 17","ports":"USB-C (USB 3 speeds)","titanium_frame":"Yes","action_button":"Yes","network":"5G, LTE","color":"Natural Titanium","warranty":"1 Year Apple Limited Warranty"}',
 NULL, '256 GB', 'Apple A17 Pro', '6.7 inch', 'Natural Titanium',
 '5G, Wi-Fi 6E, Bluetooth 5.3, NFC, Ultra Wideband', '221 g',
 1, 1, 634, 4.85),

-- ─── 7. OnePlus 12 ───────────────────────────────────────────────────────────
(7,
 'OnePlus 12 5G 256GB',
 'oneplus-12-5g-256gb',
 'ONEP-12-256',
 'The OnePlus 12 is a premium flagship offering the Snapdragon 8 Gen 3 processor, Hasselblad-tuned triple camera system, and blazing-fast 100W SUPERVOOC charging. With a 5400mAh battery and OxygenOS 14, it''s performance redefined.',
 'Snapdragon 8 Gen 3 | 12GB RAM | 256GB | 50MP Hasselblad camera | 100W charging',
 9, 12, 64999.00, 59999.00, 8,
 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800',
 '{"display":"6.82-inch QHD+ LTPO AMOLED, 120Hz, 4500 nits peak","processor":"Snapdragon 8 Gen 3","ram":"12 GB LPDDR5X","storage":"256 GB UFS 3.1","battery":"5400 mAh, 100W SUPERVOOC wired, 50W wireless","os":"OxygenOS 14 (Android 14)","camera_main":"50MP Sony LYT-808 + 48MP ultrawide + 64MP 3x telephoto","camera_front":"32MP","network":"5G, LTE","color":"Silky Black","warranty":"1 Year OnePlus Warranty"}',
 '12 GB', '256 GB', 'Snapdragon 8 Gen 3', '6.82 inch', 'Silky Black',
 '5G, Wi-Fi 7, Bluetooth 5.4, NFC', '220 g',
 0, 1, 312, 4.55),

-- ─── 8. boAt Rockerz 550 ─────────────────────────────────────────────────────
(8,
 'boAt Rockerz 550 Over-Ear Wireless Headphones',
 'boat-rockerz-550-over-ear-wireless',
 'BOAT-R550-BLK',
 'The boAt Rockerz 550 delivers booming bass and immersive sound through powerful 50mm drivers. With 20 hours of playback, foldable design, and a plush leather headband, these are the perfect value-for-money over-ear headphones.',
 'boAt Signature Sound | 50mm drivers | 20-hr playback | Foldable | Bluetooth 5.0',
 10, 15, 2990.00, 1799.00, 40,
 'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=800',
 '{"driver":"50mm dynamic","frequency":"20 Hz – 20,000 Hz","battery":"20 hours playback","charging":"Micro-USB, 2 hrs","connectivity":"Bluetooth 5.0, 3.5mm","codecs":"SBC","foldable":"Yes","weight":"220 g","color":"Black","warranty":"1 Year boAt Warranty"}',
 NULL, NULL, NULL, NULL, 'Black',
 'Bluetooth 5.0', '220 g',
 0, 1, 892, 4.20),

-- ─── 9. HP Pavilion 15 ───────────────────────────────────────────────────────
(9,
 'HP Pavilion 15 Intel Core i5 13th Gen',
 'hp-pavilion-15-core-i5-13th-gen',
 'HP-PAV15-I5',
 'The HP Pavilion 15 is a versatile everyday laptop featuring the Intel Core i5 13th Gen processor, a Full HD IPS micro-edge display, and long-lasting battery. Perfect for students and home users who need reliable performance.',
 'Intel Core i5-1335U | 8GB DDR4 | 512GB SSD | 15.6" FHD | Windows 11',
 4, 1, 74990.00, 68999.00, 8,
 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=800',
 '{"display":"15.6-inch FHD IPS 1920x1080, anti-glare, 250 nits","processor":"Intel Core i5-1335U (10-core)","ram":"8 GB DDR4 3200MHz","storage":"512 GB PCIe NVMe SSD","gpu":"Intel Iris Xe integrated","battery":"41 Whr, up to 8 hours","os":"Windows 11 Home","ports":"USB-C, 2x USB-A, HDMI, SD card, 3.5mm","camera":"720p","weight":"1.75 kg","color":"Natural Silver","warranty":"1 Year HP On-site Warranty"}',
 '8 GB', '512 GB SSD', 'Intel Core i5-1335U', '15.6 inch', 'Natural Silver',
 'Wi-Fi 6, Bluetooth 5.0', '1.75 kg',
 0, 1, 445, 4.30),

-- ─── 10. Lenovo ThinkPad X1 Carbon Gen 11 ────────────────────────────────────
(10,
 'Lenovo ThinkPad X1 Carbon Gen 11 Intel Core i7',
 'lenovo-thinkpad-x1-carbon-gen-11-i7',
 'LENV-X1C-I7',
 'The Lenovo ThinkPad X1 Carbon Gen 11 is the ultimate business ultrabook. At just 1.12 kg, it packs a 13th Gen Intel Core i7 vPro processor, a stunning 2.8K OLED display, and MIL-SPEC durability, making it the go-to choice for enterprise mobility.',
 'Intel Core i7-1365U vPro | 16GB | 512GB | 14" 2.8K OLED | 1.12 kg | MIL-SPEC',
 6, 11, 159990.00, NULL, NULL,
 'https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=800',
 '{"display":"14-inch 2.8K OLED 2880x1800, 60Hz, 100% DCI-P3","processor":"Intel Core i7-1365U vPro (10-core)","ram":"16 GB LPDDR5 5200MHz (soldered)","storage":"512 GB PCIe 4.0 SSD","gpu":"Intel Iris Xe integrated","battery":"57 Whr, up to 15 hours, Rapid Charge","os":"Windows 11 Pro","mil_spec":"MIL-STD-810H","ports":"2x Thunderbolt 4, 2x USB-A, HDMI, headphone","camera":"1080p with IR for Windows Hello","weight":"1.12 kg","color":"Deep Black","warranty":"3 Year Lenovo Premier Support"}',
 '16 GB', '512 GB SSD', 'Intel Core i7-1365U vPro', '14 inch', 'Deep Black',
 'Wi-Fi 6E, Bluetooth 5.1, Thunderbolt 4, 4G LTE optional', '1.12 kg',
 0, 1, 138, 4.70),

-- ─── 11. Samsung 65" QLED 4K TV ──────────────────────────────────────────────
(11,
 'Samsung 65" QLED 4K Smart TV (QN65QN90C)',
 'samsung-65-qled-4k-smart-tv-qn65qn90c',
 'SAMS-QN65-4K',
 'The Samsung QLED 4K QN90C features Neo QLED technology with Mini LED backlighting for exceptional contrast, Quantum HDR 32X, and a 144Hz refresh rate. Perfect for gamers and movie enthusiasts who demand the best picture quality.',
 '65" Neo QLED | Quantum HDR 32X | 4K 144Hz | Gaming Hub | Tizen OS | Alexa',
 2, 23, 139990.00, 119999.00, 14,
 'https://images.unsplash.com/photo-1593359677879-a4bb92f4834c?w=800',
 '{"display":"65-inch Neo QLED 4K 3840x2160","refresh_rate":"144Hz","hdr":"Quantum HDR 32X, HDR10+, HLG","backlighting":"Mini LED","processor":"Neo Quantum Processor 4K","smart_tv":"Tizen OS, Samsung Gaming Hub","audio":"60W, Dolby Atmos, Object Tracking Sound+","connectivity":"4x HDMI 2.1, 3x USB, Ethernet, Wi-Fi 5, Bluetooth 5.2","gaming":"ALLM, FreeSync Premium Pro, Game Bar","voice_assistants":"Bixby, Alexa, Google","color":"Titan Black","warranty":"1 Year Samsung Warranty"}',
 NULL, NULL, NULL, '65 inch', 'Titan Black',
 'Wi-Fi 5, Bluetooth 5.2, 4x HDMI 2.1', NULL,
 0, 1, 203, 4.45),

-- ─── 12. Sony Alpha A7 IV Mirrorless ─────────────────────────────────────────
(12,
 'Sony Alpha A7 IV Full-Frame Mirrorless Camera',
 'sony-alpha-a7-iv-full-frame-mirrorless',
 'SONY-A7IV',
 'The Sony Alpha A7 IV is a versatile full-frame mirrorless camera featuring a 33MP BSI CMOS sensor, 10fps continuous shooting, 4K 60p video, and Sony''s acclaimed BIONZ XR processor. It bridges the gap between photo and video with outstanding autofocus.',
 '33MP Full-Frame BSI CMOS | 10fps | 4K 60p | 5-Axis IBIS | Real-time AF | Wi-Fi',
 3, 21, 259990.00, 239999.00, 8,
 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=800',
 '{"sensor":"33MP full-frame BSI CMOS Exmor R","processor":"BIONZ XR","autofocus":"Real-time Tracking, 759 phase-detect points","iso":"100-51200 (expandable 50-204800)","burst":"10fps, up to 828 frames","video":"4K 60p, 4K 120p crop, S-Log3, S-Cinetone","ibis":"5-axis, 5.5 stops","viewfinder":"0.5-inch QXGA OLED, 3.69M dots","lcd":"3-inch tilting articulating","battery":"580 shots per charge (CIPA)","connectivity":"Wi-Fi 5 GHz, Bluetooth 5.0, USB-C","weight":"658 g (with battery)","warranty":"1 Year Sony Warranty"}',
 NULL, NULL, NULL, NULL, 'Black',
 'Wi-Fi 5 GHz, Bluetooth 5.0, USB-C 3.2', '658 g',
 0, 1, 87, 4.80),

-- ─── 13. Apple Watch Series 9 ────────────────────────────────────────────────
(13,
 'Apple Watch Series 9 GPS 45mm',
 'apple-watch-series-9-gps-45mm',
 'APPL-WS9-45',
 'The Apple Watch Series 9 features the all-new S9 SiP chip, a brighter Always-On Retina display, and the magical double-tap gesture. With advanced health sensors, ECG capability, and crash detection, it''s the most capable Apple Watch ever.',
 'S9 SiP chip | 2000 nit display | Double Tap | ECG | Crash Detection | 18hr battery',
 1, 8, 44900.00, 41900.00, 7,
 'https://images.unsplash.com/photo-1434493789847-2f02dc6ca35d?w=800',
 '{"display":"45mm Always-On Retina LTPO3 OLED, 2000 nits","processor":"Apple S9 SiP","sensors":"ECG, Blood Oxygen, Temperature, Heart Rate, Accelerometer, Gyroscope","gps":"L1, L5 dual-frequency GPS","battery":"Up to 18 hours, 36hr Low Power Mode","charging":"Magnetic fast charge, 0-80% in 45 min","os":"watchOS 10","water_resistance":"50m swim-proof","double_tap":"Yes","crash_detection":"Yes","connectivity":"Wi-Fi, Bluetooth 5.3","color":"Midnight Aluminium","strap":"45mm Sport Band","warranty":"1 Year Apple Limited Warranty"}',
 NULL, NULL, NULL, '45 mm', 'Midnight',
 'Wi-Fi 802.11b/g/n, Bluetooth 5.3, Ultra Wideband', '39 g',
 1, 1, 319, 4.65),

-- ─── 14. Samsung Galaxy Tab S9 ───────────────────────────────────────────────
(14,
 'Samsung Galaxy Tab S9 256GB Wi-Fi',
 'samsung-galaxy-tab-s9-256gb-wifi',
 'SAMS-TS9-256',
 'The Samsung Galaxy Tab S9 is a premium Android tablet featuring a Dynamic AMOLED 2X display, Snapdragon 8 Gen 2 for Galaxy, and the included S Pen. Whether for productivity or entertainment, it''s the benchmark for Android tablets.',
 'Snapdragon 8 Gen 2 | 12GB RAM | 256GB | 11" AMOLED 120Hz | S Pen included | IP68',
 2, 7, 89999.00, 79999.00, 11,
 'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=800',
 '{"display":"11-inch Dynamic AMOLED 2X, 2560x1600, 120Hz, 1600 nits","processor":"Snapdragon 8 Gen 2 for Galaxy","ram":"12 GB LPDDR5X","storage":"256 GB UFS 3.1","battery":"8400 mAh, 45W charging","os":"Android 13, One UI 5.1.1","camera_main":"13MP","camera_front":"12MP ultrawide","s_pen":"Included (IP68 rated)","connectivity":"Wi-Fi 6E, Bluetooth 5.3, USB-C 3.2","ip_rating":"IP68","color":"Graphite","warranty":"1 Year Samsung Warranty"}',
 '12 GB', '256 GB', 'Snapdragon 8 Gen 2', '11 inch', 'Graphite',
 'Wi-Fi 6E, Bluetooth 5.3, USB-C 3.2', '498 g',
 0, 1, 156, 4.50),

-- ─── 15. ASUS ZenBook 14 OLED ────────────────────────────────────────────────
(15,
 'ASUS ZenBook 14 OLED AMD Ryzen 7',
 'asus-zenbook-14-oled-amd-ryzen-7',
 'ASUS-ZB14-R7',
 'The ASUS ZenBook 14 OLED is an ultra-thin powerhouse featuring the AMD Ryzen 7 7730U processor and a stunning 2.8K OLED display. Weighing just 1.39 kg with a 75Whr battery, it''s the perfect companion for mobile professionals and creators.',
 'AMD Ryzen 7 7730U | 16GB | 512GB | 14" 2.8K OLED 90Hz | 1.39 kg | 75Whr',
 7, 10, 89990.00, 79999.00, 11,
 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800',
 '{"display":"14-inch 2.8K OLED 2880x1800, 90Hz, 600 nits peak, 100% DCI-P3","processor":"AMD Ryzen 7 7730U (8-core)","ram":"16 GB LPDDR4X (soldered)","storage":"512 GB PCIe 3.0 SSD","gpu":"AMD Radeon 610M integrated","battery":"75 Whr, up to 13 hours","os":"Windows 11 Home","ports":"Thunderbolt 4, USB-C 3.2, 2x USB-A, HDMI, microSD","camera":"1080p IR","weight":"1.39 kg","color":"Jasper Gray","warranty":"2 Year ASUS Warranty"}',
 '16 GB', '512 GB SSD', 'AMD Ryzen 7 7730U', '14 inch', 'Jasper Gray',
 'Wi-Fi 6, Bluetooth 5.1, Thunderbolt 4', '1.39 kg',
 0, 1, 267, 4.55),

-- ─── 16. Acer Nitro 5 Gaming ─────────────────────────────────────────────────
(16,
 'Acer Nitro 5 Gaming Laptop Intel Core i5',
 'acer-nitro-5-gaming-laptop-core-i5',
 'ACER-N5-I5',
 'The Acer Nitro 5 is the best entry-level gaming laptop for 2024. Featuring an Intel Core i5 13th Gen, NVIDIA RTX 4060, and a 165Hz FHD display, it delivers excellent 1080p gaming performance at a price that won''t break the bank.',
 'Intel Core i5-13420H | RTX 4060 8GB | 16GB | 512GB SSD | 165Hz FHD display',
 8, 9, 69990.00, 62999.00, 10,
 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=800',
 '{"display":"15.6-inch FHD IPS 1920x1080, 165Hz, 300 nits","processor":"Intel Core i5-13420H (8-core)","ram":"16 GB DDR5 4800MHz","storage":"512 GB PCIe 4.0 SSD","gpu":"NVIDIA GeForce RTX 4060 8GB GDDR6","battery":"57.5 Whr, up to 8 hours (idle)","os":"Windows 11 Home","cooling":"Dual fan with 4 exhaust vents, CoolBoost","rgb":"Backlit keyboard, 4-zone RGB","ports":"USB4, USB-C, 2x USB-A, HDMI 2.1, RJ45","weight":"2.7 kg","color":"Black","warranty":"1 Year Acer Warranty"}',
 '16 GB', '512 GB SSD', 'Intel Core i5-13420H', '15.6 inch', 'Black',
 'Wi-Fi 6, Bluetooth 5.1, USB4', '2.7 kg',
 0, 1, 378, 4.35),

-- ─── 17. Sony PlayStation 5 ──────────────────────────────────────────────────
(17,
 'Sony PlayStation 5 Standard Edition',
 'sony-playstation-5-standard-edition',
 'SONY-PS5-STD',
 'The Sony PlayStation 5 delivers a new era of gaming with its custom SSD (virtually no load times), the revolutionary DualSense controller with haptic feedback, and stunning 4K/120fps game support. Experience the future of console gaming.',
 '4K/120fps | Custom SSD | DualSense Haptic | Ray Tracing | Backwards Compatible',
 3, 18, 54990.00, NULL, NULL,
 'https://images.unsplash.com/photo-1606813907291-d86efa9b94db?w=800',
 '{"cpu":"AMD Zen 2, 8-core 3.5GHz","gpu":"AMD RDNA 2, 10.28 TFLOPS, Ray Tracing","ram":"16 GB GDDR6","storage":"825 GB custom SSD (5.5 GB/s read)","optical":"4K UHD Blu-ray drive","resolution":"4K 120fps, 8K support","audio":"3D Tempest Audio","controller":"DualSense with haptic feedback and adaptive triggers","usb":"USB-A, USB-C (front), USB-A x2 (rear)","hdmi":"HDMI 2.1","wifi":"Wi-Fi 6, Bluetooth 5.1","dimensions":"39 x 10.4 x 26 cm","weight":"4.5 kg","color":"White","warranty":"1 Year Sony Warranty"}',
 NULL, '825 GB SSD', 'AMD Zen 2 / RDNA 2', NULL, 'White',
 'Wi-Fi 6, Bluetooth 5.1, USB-C, USB-A', '4.5 kg',
 1, 1, 724, 4.90),

-- ─── 18. Dell 27" 4K Monitor ─────────────────────────────────────────────────
(18,
 'Dell 27" 4K UHD USB-C Monitor (P2723QE)',
 'dell-27-4k-uhd-usbc-monitor-p2723qe',
 'DELL-P2723Q',
 'The Dell P2723QE is a professional-grade 27" 4K IPS monitor with a USB-C hub featuring 65W power delivery. Ideal for architects, designers, and developers who need pixel-perfect accuracy and a clean, cable-free desk setup.',
 '27" 4K IPS | 99% sRGB | USB-C 65W | PD 65W | Height/Tilt adjustable | Flicker-free',
 5, 7, 54999.00, 49999.00, 9,
 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=800',
 '{"display":"27-inch IPS 4K 3840x2160, 60Hz","color_coverage":"99% sRGB, 99% Rec. 709","brightness":"400 nits","contrast":"1300:1","hdr":"HDR400","usbc":"USB-C with 65W Power Delivery","ports":"HDMI 1.4, DisplayPort 1.4, 4x USB-A 3.2, USB-C upstream","adjustable":"Height, tilt, swivel, pivot","flicker_free":"Yes","eye_comfort":"ComfortView Plus, Blue Light Filter","vesa":"100x100mm","weight":"7.3 kg (with stand)","color":"Black","warranty":"3 Year Dell Advanced Exchange"}',
 NULL, NULL, NULL, '27 inch', 'Black',
 'HDMI 1.4, DisplayPort 1.4, USB-C, USB-A', '7.3 kg',
 0, 1, 94, 4.60),

-- ─── 19. boAt Airdopes 141 ───────────────────────────────────────────────────
(19,
 'boAt Airdopes 141 True Wireless Earbuds',
 'boat-airdopes-141-true-wireless-earbuds',
 'BOAT-AD141-BLK',
 'The boAt Airdopes 141 TWS earbuds deliver ENx technology for crystal-clear calls, BEAST Mode for ultra-low gaming latency, and up to 42 hours of total playback. With an IPX4 rating and ergonomic fit, these are the best budget TWS earbuds available.',
 '42-hr total playback | BEAST Mode | ENx | IPX4 | Bluetooth 5.1 | 13mm driver',
 10, 17, 1499.00, 899.00, 40,
 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800',
 '{"driver":"13mm dynamic","battery_earbuds":"7 hours","battery_case":"35 hours additional (42 total)","charging":"Type-C, 1.5 hrs","beast_mode":"Ultra-low 60ms latency","enx":"Environmental Noise Cancellation calls","touch_control":"Yes","ipx_rating":"IPX4 splash-resistant","connectivity":"Bluetooth 5.1","codecs":"SBC","color":"Active Black","warranty":"1 Year boAt Warranty"}',
 NULL, NULL, NULL, NULL, 'Active Black',
 'Bluetooth 5.1', NULL,
 0, 1, 2341, 4.10),

-- ─── 20. HP DeskJet 4155e ─────────────────────────────────────────────────────
(20,
 'HP DeskJet 4155e All-in-One Inkjet Printer',
 'hp-deskjet-4155e-all-in-one-printer',
 'HP-DJ4155E',
 'The HP DeskJet 4155e is a versatile all-in-one printer offering printing, scanning, and copying with wireless connectivity. HP+ Smart Printing System and 6 months of Instant Ink included. Perfect for home offices and students.',
 'Print, Scan, Copy | Wi-Fi Direct | HP+ | Auto Two-Sided | 6 Months Instant Ink',
 4, 7, 14999.00, 12999.00, 13,
 'https://images.unsplash.com/photo-1612815154858-60aa4c59eaa6?w=800',
 '{"type":"Inkjet All-in-One","functions":"Print, Scan, Copy","print_speed_black":"20 ppm","print_speed_color":"16 ppm","resolution":"4800x1200 dpi","scan_resolution":"1200 dpi","paper_size":"A4, Letter, Legal","tray_capacity":"60 sheets","connectivity":"Wi-Fi, Wi-Fi Direct, Bluetooth, USB","mobile_print":"HP Smart App, AirPrint, Mopria","duplex":"Auto two-sided printing","display":"2.2-inch colour LCD","ink":"HP 305 cartridges","instant_ink":"6 months free","weight":"5.55 kg","color":"White","warranty":"1 Year HP Warranty"}',
 NULL, NULL, NULL, NULL, 'White',
 'Wi-Fi 5 GHz, Wi-Fi Direct, Bluetooth, USB 2.0', '5.55 kg',
 0, 1, 187, 4.25)

ON DUPLICATE KEY UPDATE
    `name`              = VALUES(`name`),
    `sale_price`        = VALUES(`sale_price`),
    `discount_percent`  = VALUES(`discount_percent`),
    `specifications`    = VALUES(`specifications`),
    `featured`          = VALUES(`featured`),
    `active`            = VALUES(`active`),
    `total_ratings`     = VALUES(`total_ratings`),
    `average_rating`    = VALUES(`average_rating`);

-- =============================================================================
-- 4. INVENTORY  (one row per product, 15–200 units)
-- =============================================================================
INSERT INTO `inventory`
    (`product_id`, `stock_quantity`, `reserved_quantity`, `reorder_level`,
     `warehouse_location`, `last_restocked_at`)
VALUES
(1,   45,  5, 10, 'A-01-L1', '2024-12-01 10:00:00'),
(2,  120, 12, 15, 'A-02-M3', '2024-12-05 09:30:00'),
(3,  200, 20, 20, 'B-01-S2', '2024-11-28 14:00:00'),
(4,   35,  3, 10, 'A-03-L2', '2024-11-20 11:00:00'),
(5,   60,  8, 10, 'A-04-L3', '2024-12-10 08:00:00'),
(6,  150, 25, 20, 'A-05-M1', '2024-12-12 10:00:00'),
(7,   80, 10, 15, 'A-06-M2', '2024-12-08 09:00:00'),
(8,  500, 50, 30, 'B-02-S1', '2024-12-01 12:00:00'),
(9,   90, 15, 15, 'A-07-L4', '2024-11-25 10:00:00'),
(10,  25,  2, 10, 'A-08-L1', '2024-11-15 14:00:00'),
(11,  40,  5, 10, 'C-01-T1', '2024-12-03 10:00:00'),
(12,  20,  2,  5, 'C-02-C1', '2024-11-10 09:00:00'),
(13, 180, 30, 20, 'A-09-W1', '2024-12-11 10:00:00'),
(14,  55,  8, 10, 'B-03-T1', '2024-12-02 11:00:00'),
(15,  75, 10, 15, 'A-10-L2', '2024-12-07 09:00:00'),
(16, 110, 15, 20, 'A-11-L5', '2024-12-09 10:00:00'),
(17,  30,  3, 10, 'C-03-G1', '2024-12-01 08:00:00'),
(18,  50,  5, 10, 'C-04-M1', '2024-11-22 10:00:00'),
(19, 800, 80, 50, 'B-04-S1', '2024-12-10 07:00:00'),
(20,  65, 10, 15, 'C-05-P1', '2024-11-30 10:00:00')

ON DUPLICATE KEY UPDATE
    `stock_quantity`    = VALUES(`stock_quantity`),
    `warehouse_location`= VALUES(`warehouse_location`);

-- =============================================================================
-- 5. CUSTOMERS
--    BCrypt hashes (strength 10):
--      Admin@123   → $2a$10$N.zmdr9zkuotX7NHSmJ.IOGAKwNkEkBGh7cAFGSFBdMJXBdTM5EAa
--      Customer@123→ $2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi
--      Manager@123 → $2a$10$TqO3MFEGd6YpqCHf8WMsO.xhDK9fISvjWj1ONVK6N7vXM7Z7fKYW6
-- =============================================================================
INSERT INTO `customers`
    (`id`, `first_name`, `last_name`, `email`, `password`, `phone`,
     `role`, `active`, `email_verified`, `gender`)
VALUES
(1, 'Admin',  'User',    'admin@electronicstore.com',
    '$2a$10$N.zmdr9zkuotX7NHSmJ.IOGAKwNkEkBGh7cAFGSFBdMJXBdTM5EAa',
    '9000000001', 'ROLE_ADMIN', 1, 1, 'MALE'),

(2, 'John',   'Doe',     'john@example.com',
    '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    '9000000002', 'ROLE_CUSTOMER', 1, 1, 'MALE'),

(3, 'Store',  'Manager', 'manager@electronicstore.com',
    '$2a$10$TqO3MFEGd6YpqCHf8WMsO.xhDK9fISvjWj1ONVK6N7vXM7Z7fKYW6',
    '9000000003', 'ROLE_MANAGER', 1, 1, 'OTHER')

ON DUPLICATE KEY UPDATE
    `role`           = VALUES(`role`),
    `active`         = VALUES(`active`),
    `email_verified` = VALUES(`email_verified`);

-- =============================================================================
-- 6. ADDRESSES (sample addresses for John Doe)
-- =============================================================================
INSERT INTO `addresses`
    (`id`, `customer_id`, `full_name`, `phone`, `address_line1`, `address_line2`,
     `city`, `state`, `pincode`, `country`, `address_type`, `is_default`)
VALUES
(1, 2, 'John Doe', '9000000002',
    '42, Sunflower Society, MG Road', 'Near Central Park',
    'Bengaluru', 'Karnataka', '560001', 'India', 'HOME', 1),

(2, 2, 'John Doe', '9000000002',
    'TechPark Tower 3, 8th Floor, Outer Ring Road', NULL,
    'Bengaluru', 'Karnataka', '560103', 'India', 'WORK', 0)

ON DUPLICATE KEY UPDATE `is_default` = VALUES(`is_default`);

-- =============================================================================
-- 7. REVIEWS (5 sample reviews)
-- =============================================================================
INSERT INTO `reviews`
    (`product_id`, `customer_id`, `rating`, `title`, `comment`, `verified`, `approved`)
VALUES
-- MacBook Pro 16" – John Doe
(1, 2, 5,
 'Best laptop I have ever owned!',
 'The M3 Pro chip is absolutely incredible. I run Xcode, Figma, and Docker simultaneously with zero slowdown. Battery lasts all day and the Liquid Retina XDR display is stunning. Worth every penny for professional use.',
 1, 1),

-- Samsung Galaxy S24 Ultra – John Doe
(2, 2, 5,
 'The S Pen makes it indispensable',
 'I switched from iPhone to the S24 Ultra and I couldn''t be happier. The 200MP camera produces breathtaking photos, Galaxy AI features are genuinely useful, and the integrated S Pen is a game-changer for taking notes on the go. Highly recommended!',
 1, 1),

-- Sony WH-1000XM5 – John Doe
(3, 2, 4,
 'Excellent ANC, comfortable, but no folding',
 'The noise cancellation on these headphones is the best I have ever experienced – it truly makes background noise disappear. Sound quality is excellent, multipoint works seamlessly. The only downside is that they no longer fold, making them bulkier to pack. Still a 4-star product.',
 1, 1),

-- iPhone 15 Pro Max – John Doe
(6, 2, 5,
 'Simply the best smartphone available',
 'The titanium frame feels premium in hand and the camera system is extraordinary. The 5x telephoto is incredibly versatile and the A17 Pro handles everything I throw at it. USB-C is finally here and it makes a huge difference. iOS 17 is rock solid.',
 1, 1),

-- Sony PlayStation 5 – John Doe
(17, 2, 5,
 'Next-generation gaming is real',
 'The PS5 has completely changed how I experience gaming. Load times are basically non-existent, the DualSense haptic feedback is immersive beyond words, and exclusives like Spider-Man 2 and Demon''s Souls are jaw-dropping. Cannot recommend highly enough!',
 1, 1)

ON DUPLICATE KEY UPDATE
    `rating`   = VALUES(`rating`),
    `comment`  = VALUES(`comment`),
    `approved` = VALUES(`approved`);

-- Refresh denormalised rating columns after seeding
UPDATE `products` p
SET
    p.`total_ratings`  = (SELECT COUNT(*)           FROM `reviews` r WHERE r.`product_id` = p.`id` AND r.`approved` = 1),
    p.`average_rating` = (SELECT COALESCE(AVG(rating), 0.00) FROM `reviews` r WHERE r.`product_id` = p.`id` AND r.`approved` = 1)
WHERE p.`id` IN (1, 2, 3, 6, 17);

-- =============================================================================
-- 8. COUPONS (3 promotional coupons)
-- =============================================================================
INSERT INTO `coupons`
    (`id`, `code`, `description`, `discount_type`, `discount_value`,
     `minimum_order_value`, `maximum_discount`,
     `usage_limit`, `used_count`,
     `valid_from`, `valid_to`, `active`)
VALUES
-- 10% off with max ₹500 discount, min order ₹999
(1, 'SAVE10',
 'Get 10% off on orders above ₹999. Maximum discount capped at ₹500. Valid for one year.',
 'PERCENT', 10.00, 999.00, 500.00,
 NULL, 0,
 '2024-01-01 00:00:00', '2026-12-31 23:59:59', 1),

-- Flat ₹500 off on orders above ₹2999
(2, 'FLAT500',
 'Flat ₹500 off on orders above ₹2,999. No cap on this fixed discount.',
 'FIXED', 500.00, 2999.00, NULL,
 200, 0,
 '2024-01-01 00:00:00', '2026-12-31 23:59:59', 1),

-- 15% off for new users, max ₹1000 discount, no minimum
(3, 'NEWUSER',
 'New user exclusive – 15% off your first order! Maximum discount capped at ₹1,000. No minimum order value.',
 'PERCENT', 15.00, 0.00, 1000.00,
 1, 0,
 '2024-01-01 00:00:00', '2026-12-31 23:59:59', 1)

ON DUPLICATE KEY UPDATE
    `description`         = VALUES(`description`),
    `discount_value`      = VALUES(`discount_value`),
    `minimum_order_value` = VALUES(`minimum_order_value`),
    `maximum_discount`    = VALUES(`maximum_discount`),
    `active`              = VALUES(`active`);

-- =============================================================================
SET FOREIGN_KEY_CHECKS = 1;
-- =============================================================================
-- End of data.sql
-- =============================================================================
