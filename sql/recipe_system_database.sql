-- =====================================================================
-- IT125 Group Project - Part 3: Database Implementation
-- Recipe and Meal Planning Management System
-- Sections: 1) Schema  2) Sample data  3) Views  4) Queries  5) Constraint tests
-- =====================================================================

-- =====================================================================
-- CREATE DATABASE
-- =====================================================================
DROP DATABASE IF EXISTS recipe_system_database;

CREATE DATABASE recipe_system_database;

USE recipe_system_database;


-- =====================================================================
-- 1. SCHEMA
-- =====================================================================
CREATE TABLE Household (
  household_id   INT AUTO_INCREMENT PRIMARY KEY,
  household_name VARCHAR(100) NOT NULL
);

CREATE TABLE `User` (
  user_id      INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(100) NOT NULL,
  email        VARCHAR(150) NOT NULL,
  role         ENUM('Administrator','Home Cook','Family Member') NOT NULL DEFAULT 'Home Cook',
  household_id INT NOT NULL,
  CONSTRAINT uq_user_email UNIQUE (email),
  CONSTRAINT fk_user_household FOREIGN KEY (household_id)
    REFERENCES Household(household_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Recipe (
  recipe_id        INT AUTO_INCREMENT PRIMARY KEY,
  user_id          INT NOT NULL,                 -- owner
  title            VARCHAR(150) NOT NULL,
  description      VARCHAR(255),
  prep_time        INT NOT NULL DEFAULT 0,       -- minutes
  cook_time        INT NOT NULL DEFAULT 0,       -- minutes
  dietary_type     VARCHAR(30) NOT NULL,
  allergen_warning VARCHAR(150) NOT NULL DEFAULT 'None',
  is_shared        BOOLEAN NOT NULL DEFAULT 0,
  CONSTRAINT fk_recipe_user FOREIGN KEY (user_id)
    REFERENCES `User`(user_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_recipe_times CHECK (prep_time >= 0 AND cook_time >= 0),
  CONSTRAINT chk_recipe_diet CHECK (dietary_type IN ('Vegetarian','Vegan','Non-Vegetarian','Pescatarian')),
  INDEX idx_recipe_title (title),
  INDEX idx_recipe_diet (dietary_type),
  INDEX idx_recipe_user (user_id)
);

CREATE TABLE Recipe_Step (
  step_id     INT AUTO_INCREMENT PRIMARY KEY,
  recipe_id   INT NOT NULL,
  step_number INT NOT NULL,
  instruction TEXT NOT NULL,
  CONSTRAINT fk_step_recipe FOREIGN KEY (recipe_id)
    REFERENCES Recipe(recipe_id) ON DELETE CASCADE,
  CONSTRAINT chk_step_number CHECK (step_number > 0),
  CONSTRAINT uq_recipe_step UNIQUE (recipe_id, step_number)
);

CREATE TABLE Ingredient (
  ingredient_id INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  unit          VARCHAR(20)  NOT NULL,
  CONSTRAINT uq_ingredient_name UNIQUE (name)
);

CREATE TABLE Recipe_Ingredient (
  recipe_id     INT NOT NULL,
  ingredient_id INT NOT NULL,
  quantity      DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (recipe_id, ingredient_id),
  CONSTRAINT fk_ri_recipe FOREIGN KEY (recipe_id)
    REFERENCES Recipe(recipe_id) ON DELETE CASCADE,
  CONSTRAINT fk_ri_ingredient FOREIGN KEY (ingredient_id)
    REFERENCES Ingredient(ingredient_id) ON DELETE RESTRICT,
  CONSTRAINT chk_ri_quantity CHECK (quantity > 0),
  INDEX idx_ri_ingredient (ingredient_id)
);

CREATE TABLE Category (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(60) NOT NULL,
  CONSTRAINT uq_category_name UNIQUE (name)
);

CREATE TABLE Recipe_Category (
  recipe_id   INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (recipe_id, category_id),
  CONSTRAINT fk_rc_recipe FOREIGN KEY (recipe_id)
    REFERENCES Recipe(recipe_id) ON DELETE CASCADE,
  CONSTRAINT fk_rc_category FOREIGN KEY (category_id)
    REFERENCES Category(category_id) ON DELETE RESTRICT,
  INDEX idx_rc_category (category_id)
);

CREATE TABLE Favorite (
  user_id   INT NOT NULL,
  recipe_id INT NOT NULL,
  PRIMARY KEY (user_id, recipe_id),
  CONSTRAINT fk_fav_user FOREIGN KEY (user_id)
    REFERENCES `User`(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_fav_recipe FOREIGN KEY (recipe_id)
    REFERENCES Recipe(recipe_id) ON DELETE CASCADE,
  INDEX idx_fav_recipe (recipe_id)
);

-- =====================================================================
-- 2. SAMPLE DATA (parents are inserted before children)
-- =====================================================================

-- Household (40 rows)
INSERT INTO Household (household_id, household_name) VALUES
(1, 'The Ahmed Household'),
(2, 'The Brooks Household'),
(3, 'The Castillo Household'),
(4, 'The Dawson Household'),
(5, 'The Evans Household'),
(6, 'The Foster Household'),
(7, 'The Garcia Household'),
(8, 'The Hughes Household'),
(9, 'The Ibrahim Household'),
(10, 'The Jensen Household'),
(11, 'The Kim Household'),
(12, 'The Lopez Household'),
(13, 'The Mitchell Household'),
(14, 'The Nguyen Household'),
(15, 'The Okafor Household'),
(16, 'The Patel Household'),
(17, 'The Quinn Household'),
(18, 'The Rossi Household'),
(19, 'The Sato Household'),
(20, 'The Turner Household'),
(21, 'The Morales Household'),
(22, 'The Walsh Household'),
(23, 'The Bergstrom Household'),
(24, 'The Khoury Household'),
(25, 'The Bauer Household'),
(26, 'The Mendoza Household'),
(27, 'The Novak Household'),
(28, 'The Fischer Household'),
(29, 'The Diaz Household'),
(30, 'The Hoffman Household'),
(31, 'The Vance Household'),
(32, 'The Delgado Household'),
(33, 'The Keller Household'),
(34, 'The Wong Household'),
(35, 'The Abbott Household'),
(36, 'The Perrin Household'),
(37, 'The Solis Household'),
(38, 'The Becker Household'),
(39, 'The Cruz Household'),
(40, 'The Snyder Household');

-- User (60 rows)
INSERT INTO `User` (user_id, name, email, role, household_id) VALUES
(1, 'Sara Ahmed', 'sara.ahmed@example.com', 'Administrator', 1),
(2, 'Daniel Ahmed', 'daniel.ahmed@example.com', 'Family Member', 1),
(3, 'Maria Brooks', 'maria.brooks@example.com', 'Home Cook', 2),
(4, 'James Brooks', 'james.brooks@example.com', 'Family Member', 2),
(5, 'Aisha Castillo', 'aisha.castillo@example.com', 'Home Cook', 3),
(6, 'Liam Castillo', 'liam.castillo@example.com', 'Family Member', 3),
(7, 'Priya Dawson', 'priya.dawson@example.com', 'Home Cook', 4),
(8, 'Noah Dawson', 'noah.dawson@example.com', 'Family Member', 4),
(9, 'Elena Evans', 'elena.evans@example.com', 'Home Cook', 5),
(10, 'Omar Evans', 'omar.evans@example.com', 'Family Member', 5),
(11, 'Grace Foster', 'grace.foster@example.com', 'Home Cook', 6),
(12, 'Lucas Foster', 'lucas.foster@example.com', 'Family Member', 6),
(13, 'Mei Garcia', 'mei.garcia@example.com', 'Home Cook', 7),
(14, 'Ethan Garcia', 'ethan.garcia@example.com', 'Family Member', 7),
(15, 'Fatima Hughes', 'fatima.hughes@example.com', 'Home Cook', 8),
(16, 'Mason Hughes', 'mason.hughes@example.com', 'Family Member', 8),
(17, 'Chloe Ibrahim', 'chloe.ibrahim@example.com', 'Home Cook', 9),
(18, 'Arjun Ibrahim', 'arjun.ibrahim@example.com', 'Family Member', 9),
(19, 'Hannah Jensen', 'hannah.jensen@example.com', 'Home Cook', 10),
(20, 'Diego Jensen', 'diego.jensen@example.com', 'Family Member', 10),
(21, 'Olivia Kim', 'olivia.kim@example.com', 'Administrator', 11),
(22, 'Samuel Kim', 'samuel.kim@example.com', 'Family Member', 11),
(23, 'Yuki Lopez', 'yuki.lopez@example.com', 'Home Cook', 12),
(24, 'Isaac Lopez', 'isaac.lopez@example.com', 'Family Member', 12),
(25, 'Nora Mitchell', 'nora.mitchell@example.com', 'Home Cook', 13),
(26, 'Carlos Mitchell', 'carlos.mitchell@example.com', 'Family Member', 13),
(27, 'Zoe Nguyen', 'zoe.nguyen@example.com', 'Home Cook', 14),
(28, 'Ahmed Nguyen', 'ahmed.nguyen@example.com', 'Family Member', 14),
(29, 'Emma Okafor', 'emma.okafor@example.com', 'Home Cook', 15),
(30, 'Victor Okafor', 'victor.okafor@example.com', 'Family Member', 15),
(31, 'Leah Patel', 'leah.patel@example.com', 'Home Cook', 16),
(32, 'Jonas Patel', 'jonas.patel@example.com', 'Family Member', 16),
(33, 'Amara Quinn', 'amara.quinn@example.com', 'Home Cook', 17),
(34, 'Henry Quinn', 'henry.quinn@example.com', 'Family Member', 17),
(35, 'Sofia Rossi', 'sofia.rossi@example.com', 'Home Cook', 18),
(36, 'Tariq Rossi', 'tariq.rossi@example.com', 'Family Member', 18),
(37, 'Ruby Sato', 'ruby.sato@example.com', 'Home Cook', 19),
(38, 'Felix Sato', 'felix.sato@example.com', 'Family Member', 19),
(39, 'Lina Turner', 'lina.turner@example.com', 'Home Cook', 20),
(40, 'Owen Turner', 'owen.turner@example.com', 'Family Member', 20),
(41, 'Mateo Morales', 'mateo.morales@example.com', 'Home Cook', 21),
(42, 'Claire Walsh', 'claire.walsh@example.com', 'Home Cook', 22),
(43, 'Astrid Bergstrom', 'astrid.bergstrom@example.com', 'Home Cook', 23),
(44, 'Nadia Khoury', 'nadia.khoury@example.com', 'Home Cook', 24),
(45, 'Lukas Bauer', 'lukas.bauer@example.com', 'Home Cook', 25),
(46, 'Camila Mendoza', 'camila.mendoza@example.com', 'Home Cook', 26),
(47, 'Tomas Novak', 'tomas.novak@example.com', 'Home Cook', 27),
(48, 'Hannah Fischer', 'hannah.fischer@example.com', 'Home Cook', 28),
(49, 'Diego Diaz', 'diego.diaz@example.com', 'Home Cook', 29),
(50, 'Clara Hoffman', 'clara.hoffman@example.com', 'Home Cook', 30),
(51, 'Evan Vance', 'evan.vance@example.com', 'Home Cook', 31),
(52, 'Valeria Delgado', 'valeria.delgado@example.com', 'Home Cook', 32),
(53, 'Max Keller', 'max.keller@example.com', 'Home Cook', 33),
(54, 'Chloe Wong', 'chloe.wong@example.com', 'Home Cook', 34),
(55, 'Arthur Abbott', 'arthur.abbott@example.com', 'Home Cook', 35),
(56, 'Margaux Perrin', 'margaux.perrin@example.com', 'Home Cook', 36),
(57, 'Javier Solis', 'javier.solis@example.com', 'Home Cook', 37),
(58, 'Freya Becker', 'freya.becker@example.com', 'Home Cook', 38),
(59, 'Sofia Cruz', 'sofia.cruz@example.com', 'Home Cook', 39),
(60, 'Wyatt Snyder', 'wyatt.snyder@example.com', 'Home Cook', 40);

-- Ingredient (40 rows)
INSERT INTO Ingredient (ingredient_id, name, unit) VALUES
(1, 'Eggs', 'piece'),
(2, 'Flour', 'g'),
(3, 'Milk', 'ml'),
(4, 'Butter', 'g'),
(5, 'Sugar', 'g'),
(6, 'Salt', 'tsp'),
(7, 'Black Pepper', 'tsp'),
(8, 'Olive Oil', 'tbsp'),
(9, 'Garlic', 'clove'),
(10, 'Onion', 'piece'),
(11, 'Tomato', 'piece'),
(12, 'Chicken Breast', 'g'),
(13, 'Ground Beef', 'g'),
(14, 'Pasta', 'g'),
(15, 'Rice', 'g'),
(16, 'Cheddar Cheese', 'g'),
(17, 'Parmesan Cheese', 'g'),
(18, 'Spinach', 'g'),
(19, 'Potato', 'piece'),
(20, 'Carrot', 'piece'),
(21, 'Bell Pepper', 'piece'),
(22, 'Mushrooms', 'g'),
(23, 'Lemon', 'piece'),
(24, 'Basil', 'g'),
(25, 'Soy Sauce', 'tbsp'),
(26, 'Ginger', 'g'),
(27, 'Chickpeas', 'g'),
(28, 'Tofu', 'g'),
(29, 'Banana', 'piece'),
(30, 'Oats', 'g'),
(31, 'Honey', 'tbsp'),
(32, 'Yogurt', 'g'),
(33, 'Avocado', 'piece'),
(34, 'Bread', 'slice'),
(35, 'Salmon', 'g'),
(36, 'Shrimp', 'g'),
(37, 'Cocoa Powder', 'g'),
(38, 'Vanilla Extract', 'tsp'),
(39, 'Baking Powder', 'tsp'),
(40, 'Tortilla', 'piece');

-- Category (40 rows)
INSERT INTO Category (category_id, name) VALUES
(1, 'Breakfast'),
(2, 'Brunch'),
(3, 'Lunch'),
(4, 'Dinner'),
(5, 'Dessert'),
(6, 'Snack'),
(7, 'Appetizer'),
(8, 'Soup'),
(9, 'Salad'),
(10, 'Side Dish'),
(11, 'Italian'),
(12, 'Mexican'),
(13, 'Asian'),
(14, 'Indian'),
(15, 'Mediterranean'),
(16, 'American'),
(17, 'Quick & Easy'),
(18, 'Baking'),
(19, 'Healthy'),
(20, 'Comfort Food'),
(21, 'Seafood'),
(22, 'Pasta'),
(23, 'Rice Dishes'),
(24, 'Sandwiches'),
(25, 'Kid-Friendly'),
(26, 'Meal Prep'),
(27, 'One-Pot'),
(28, 'High Protein'),
(29, 'Holiday'),
(30, 'Budget-Friendly'),
(31, 'Grilled'),
(32, 'Weeknight Dinner'),
(33, 'Thanksgiving'),
(34, 'Christmas'),
(35, 'Cookies'),
(36, 'Slow Cooker'),
(37, 'Gluten-Free Friendly'),
(38, 'Dairy-Free Friendly'),
(39, 'Party & Potluck'),
(40, 'Drinks & Smoothies');

-- Recipe (40 rows)
INSERT INTO Recipe (recipe_id, user_id, title, description, prep_time, cook_time, dietary_type, allergen_warning, is_shared) VALUES
(1, 1, 'Fluffy Pancakes', 'A simple, reliable recipe for fluffy pancakes.', 10, 15, 'Vegetarian', 'Eggs, dairy, gluten', 1),
(2, 3, 'Cheese Omelet', 'A simple, reliable recipe for cheese omelet.', 5, 5, 'Vegetarian', 'Eggs, dairy', 1),
(3, 5, 'Overnight Oats', 'A simple, reliable recipe for overnight oats.', 5, 0, 'Vegetarian', 'Dairy', 1),
(4, 7, 'Avocado Toast', 'A simple, reliable recipe for avocado toast.', 5, 3, 'Vegan', 'Gluten', 0),
(5, 9, 'Spaghetti Bolognese', 'A simple, reliable recipe for spaghetti bolognese.', 15, 45, 'Non-Vegetarian', 'Gluten', 1),
(6, 11, 'Pasta Pomodoro', 'A simple, reliable recipe for pasta pomodoro.', 10, 20, 'Vegetarian', 'Gluten, dairy', 1),
(7, 13, 'Chicken Stir-Fry', 'A simple, reliable recipe for chicken stir-fry.', 15, 12, 'Non-Vegetarian', 'Soy', 1),
(8, 15, 'Veggie Fried Rice', 'A simple, reliable recipe for veggie fried rice.', 10, 12, 'Vegan', 'Soy', 0),
(9, 17, 'Tomato Soup', 'A simple, reliable recipe for tomato soup.', 10, 25, 'Vegan', 'None', 1),
(10, 19, 'Chicken Noodle Soup', 'A simple, reliable recipe for chicken noodle soup.', 15, 35, 'Non-Vegetarian', 'Gluten', 1),
(11, 21, 'Chickpea Salad', 'A simple, reliable recipe for chickpea salad.', 10, 0, 'Vegan', 'None', 1),
(12, 23, 'Spinach Mushroom Frittata', 'A simple, reliable recipe for spinach mushroom frittata.', 10, 20, 'Vegetarian', 'Eggs, dairy', 0),
(13, 25, 'Beef Tacos', 'A simple, reliable recipe for beef tacos.', 15, 15, 'Non-Vegetarian', 'Gluten, dairy', 1),
(14, 27, 'Veggie Tacos', 'A simple, reliable recipe for veggie tacos.', 15, 10, 'Vegan', 'Gluten', 1),
(15, 29, 'Grilled Cheese Sandwich', 'A simple, reliable recipe for grilled cheese sandwich.', 5, 8, 'Vegetarian', 'Gluten, dairy', 1),
(16, 31, 'Lemon Garlic Salmon', 'A simple, reliable recipe for lemon garlic salmon.', 10, 15, 'Pescatarian', 'Fish', 0),
(17, 33, 'Garlic Shrimp Pasta', 'A simple, reliable recipe for garlic shrimp pasta.', 10, 15, 'Pescatarian', 'Shellfish, gluten', 1),
(18, 35, 'Roasted Potatoes', 'A simple, reliable recipe for roasted potatoes.', 10, 40, 'Vegan', 'None', 1),
(19, 37, 'Mashed Potatoes', 'A simple, reliable recipe for mashed potatoes.', 10, 20, 'Vegetarian', 'Dairy', 1),
(20, 39, 'Banana Bread', 'A simple, reliable recipe for banana bread.', 15, 55, 'Vegetarian', 'Eggs, gluten, dairy', 0),
(21, 1, 'Chocolate Brownies', 'A simple, reliable recipe for chocolate brownies.', 15, 25, 'Vegetarian', 'Eggs, gluten, dairy', 1),
(22, 3, 'Banana Oat Smoothie', 'A simple, reliable recipe for banana oat smoothie.', 5, 0, 'Vegetarian', 'Dairy', 1),
(23, 5, 'Chickpea Curry', 'A simple, reliable recipe for chickpea curry.', 10, 25, 'Vegan', 'None', 1),
(24, 7, 'Tofu Stir-Fry', 'A simple, reliable recipe for tofu stir-fry.', 15, 12, 'Vegan', 'Soy', 0),
(25, 9, 'Mushroom Risotto', 'A simple, reliable recipe for mushroom risotto.', 10, 35, 'Vegetarian', 'Dairy', 1),
(26, 11, 'Chicken Fried Rice', 'A simple, reliable recipe for chicken fried rice.', 10, 15, 'Non-Vegetarian', 'Eggs, soy', 1),
(27, 13, 'Honey Soy Chicken', 'A simple, reliable recipe for honey soy chicken.', 10, 25, 'Non-Vegetarian', 'Soy', 1),
(28, 15, 'Garlic Parmesan Chicken', 'A simple, reliable recipe for garlic parmesan chicken.', 10, 25, 'Non-Vegetarian', 'Dairy', 0),
(29, 17, 'Stuffed Bell Peppers', 'A simple, reliable recipe for stuffed bell peppers.', 20, 35, 'Non-Vegetarian', 'Dairy', 1),
(30, 19, 'Spinach Avocado Salad', 'A simple, reliable recipe for spinach avocado salad.', 10, 0, 'Vegan', 'None', 1),
(31, 21, 'Yogurt Parfait', 'A simple, reliable recipe for yogurt parfait.', 5, 0, 'Vegetarian', 'Dairy', 1),
(32, 23, 'Scrambled Eggs on Toast', 'A simple, reliable recipe for scrambled eggs on toast.', 5, 5, 'Vegetarian', 'Eggs, dairy, gluten', 0),
(33, 25, 'Cheese Quesadilla', 'A simple, reliable recipe for cheese quesadilla.', 5, 8, 'Vegetarian', 'Gluten, dairy', 1),
(34, 27, 'Beef Burger', 'A simple, reliable recipe for beef burger.', 15, 12, 'Non-Vegetarian', 'Gluten, dairy', 1),
(35, 29, 'Roast Chicken and Vegetables', 'A simple, reliable recipe for roast chicken and vegetables.', 15, 75, 'Non-Vegetarian', 'None', 1),
(36, 31, 'Vanilla Pudding', 'A simple, reliable recipe for vanilla pudding.', 10, 10, 'Vegetarian', 'Dairy, eggs', 0),
(37, 33, 'Honey Lemon Yogurt Cake', 'A simple, reliable recipe for honey lemon yogurt cake.', 15, 40, 'Vegetarian', 'Eggs, dairy, gluten', 1),
(38, 35, 'Veggie Pasta Bake', 'A simple, reliable recipe for veggie pasta bake.', 15, 30, 'Vegetarian', 'Gluten, dairy', 1),
(39, 37, 'Salmon Rice Bowl', 'A simple, reliable recipe for salmon rice bowl.', 10, 15, 'Pescatarian', 'Fish, soy', 1),
(40, 39, 'Oatmeal Cookies', 'A simple, reliable recipe for oatmeal cookies.', 15, 12, 'Vegetarian', 'Eggs, gluten, dairy', 0);

-- Recipe_Step (120 rows)
INSERT INTO Recipe_Step (step_id, recipe_id, step_number, instruction) VALUES
(1, 1, 1, 'Whisk the dry ingredients together'),
(2, 1, 2, 'Mix in eggs, milk and melted butter until just combined'),
(3, 1, 3, 'Cook ladlefuls on a buttered pan until golden on both sides'),
(4, 2, 1, 'Whisk eggs with salt and pepper'),
(5, 2, 2, 'Melt butter in a pan and pour in the eggs'),
(6, 2, 3, 'Add cheese, fold the omelet and serve'),
(7, 3, 1, 'Combine oats, milk and yogurt in a jar'),
(8, 3, 2, 'Stir in honey and refrigerate overnight'),
(9, 3, 3, 'Top with sliced banana before eating'),
(10, 4, 1, 'Toast the bread until crisp'),
(11, 4, 2, 'Mash avocado with lemon juice, salt and pepper'),
(12, 4, 3, 'Spread over the toast and serve'),
(13, 5, 1, 'Saute onion and garlic in olive oil'),
(14, 5, 2, 'Brown the beef, add chopped tomatoes and simmer 30 minutes'),
(15, 5, 3, 'Boil pasta and toss with the sauce'),
(16, 6, 1, 'Boil the pasta until al dente'),
(17, 6, 2, 'Cook garlic and tomatoes in olive oil until saucy'),
(18, 6, 3, 'Toss with pasta, basil and parmesan'),
(19, 7, 1, 'Slice chicken and vegetables thinly'),
(20, 7, 2, 'Stir-fry chicken, then add vegetables, soy sauce, ginger and garlic'),
(21, 7, 3, 'Serve over cooked rice'),
(22, 8, 1, 'Cook rice ahead and let it cool'),
(23, 8, 2, 'Stir-fry onion, carrot, garlic and ginger'),
(24, 8, 3, 'Add rice and soy sauce and toss until hot'),
(25, 9, 1, 'Saute onion and garlic in olive oil'),
(26, 9, 2, 'Add tomatoes and simmer for 20 minutes'),
(27, 9, 3, 'Blend smooth and finish with basil'),
(28, 10, 1, 'Simmer chicken with onion and carrot in water'),
(29, 10, 2, 'Shred the chicken and return it to the pot'),
(30, 10, 3, 'Add pasta and cook until tender'),
(31, 11, 1, 'Drain and rinse the chickpeas'),
(32, 11, 2, 'Dice tomato and onion'),
(33, 11, 3, 'Toss everything with lemon juice, olive oil and salt'),
(34, 12, 1, 'Saute mushrooms and spinach in olive oil'),
(35, 12, 2, 'Pour in beaten eggs and sprinkle with cheese'),
(36, 12, 3, 'Bake at 190C until set'),
(37, 13, 1, 'Brown the beef with onion and salt'),
(38, 13, 2, 'Warm the tortillas'),
(39, 13, 3, 'Fill with beef, tomato and cheese'),
(40, 14, 1, 'Pan-fry chickpeas with salt until crisp'),
(41, 14, 2, 'Mash avocado with lemon juice'),
(42, 14, 3, 'Assemble tacos with chickpeas, avocado and tomato'),
(43, 15, 1, 'Butter one side of each bread slice'),
(44, 15, 2, 'Layer cheese between slices, butter side out'),
(45, 15, 3, 'Grill in a pan until golden and melted'),
(46, 16, 1, 'Rub salmon with olive oil, garlic, salt and pepper'),
(47, 16, 2, 'Top with lemon slices'),
(48, 16, 3, 'Bake at 200C for 12 to 15 minutes'),
(49, 17, 1, 'Boil the pasta until al dente'),
(50, 17, 2, 'Saute garlic and shrimp in olive oil until pink'),
(51, 17, 3, 'Toss with pasta, lemon juice and parmesan'),
(52, 18, 1, 'Cut potatoes into chunks'),
(53, 18, 2, 'Toss with olive oil, garlic, salt and pepper'),
(54, 18, 3, 'Roast at 220C for 40 minutes, turning once'),
(55, 19, 1, 'Peel and boil potatoes until tender'),
(56, 19, 2, 'Drain and mash with butter'),
(57, 19, 3, 'Stir in warm milk and salt'),
(58, 20, 1, 'Mash bananas and mix with melted butter, sugar, eggs and vanilla'),
(59, 20, 2, 'Fold in flour and baking powder'),
(60, 20, 3, 'Bake in a loaf pan at 175C for 55 minutes'),
(61, 21, 1, 'Melt butter and whisk in sugar, eggs and vanilla'),
(62, 21, 2, 'Fold in cocoa and flour'),
(63, 21, 3, 'Bake at 175C for 25 minutes and cool before cutting'),
(64, 22, 1, 'Peel and slice the bananas'),
(65, 22, 2, 'Add all ingredients to a blender'),
(66, 22, 3, 'Blend until smooth and serve cold'),
(67, 23, 1, 'Saute onion, garlic and ginger'),
(68, 23, 2, 'Add tomatoes and chickpeas and simmer 20 minutes'),
(69, 23, 3, 'Stir in spinach and serve over rice'),
(70, 24, 1, 'Press and cube the tofu'),
(71, 24, 2, 'Pan-fry tofu until golden'),
(72, 24, 3, 'Add vegetables, ginger, garlic and soy sauce and stir-fry'),
(73, 25, 1, 'Saute onion, garlic and mushrooms in butter'),
(74, 25, 2, 'Add rice and ladle in hot stock gradually, stirring'),
(75, 25, 3, 'Finish with parmesan'),
(76, 26, 1, 'Cook and dice the chicken'),
(77, 26, 2, 'Scramble the eggs in the same pan'),
(78, 26, 3, 'Add rice, carrot, garlic and soy sauce and toss until hot'),
(79, 27, 1, 'Mix soy sauce, honey, garlic and ginger'),
(80, 27, 2, 'Coat chicken and marinate 20 minutes'),
(81, 27, 3, 'Bake at 200C for 25 minutes'),
(82, 28, 1, 'Season chicken with pepper and sear in olive oil'),
(83, 28, 2, 'Add garlic and butter to the pan'),
(84, 28, 3, 'Top with parmesan and bake until cooked through'),
(85, 29, 1, 'Brown beef with onion and mix with rice and tomato'),
(86, 29, 2, 'Stuff the hollowed peppers'),
(87, 29, 3, 'Top with cheese and bake at 190C for 30 minutes'),
(88, 30, 1, 'Wash and dry the spinach'),
(89, 30, 2, 'Slice tomato and avocado'),
(90, 30, 3, 'Toss with lemon juice, olive oil and salt'),
(91, 31, 1, 'Slice the banana'),
(92, 31, 2, 'Layer yogurt, oats and banana in a glass'),
(93, 31, 3, 'Drizzle with honey'),
(94, 32, 1, 'Whisk eggs with milk and salt'),
(95, 32, 2, 'Cook gently in butter, stirring'),
(96, 32, 3, 'Serve on toasted bread'),
(97, 33, 1, 'Sprinkle cheese, pepper and onion over one tortilla'),
(98, 33, 2, 'Top with the second tortilla'),
(99, 33, 3, 'Cook in a dry pan until crisp on both sides'),
(100, 34, 1, 'Mix beef with salt and shape into patties'),
(101, 34, 2, 'Grill 5 to 6 minutes per side'),
(102, 34, 3, 'Serve in buns with cheese, tomato and onion'),
(103, 35, 1, 'Rub chicken with olive oil, garlic and salt'),
(104, 35, 2, 'Surround with potatoes and carrots'),
(105, 35, 3, 'Roast at 190C for about 75 minutes'),
(106, 36, 1, 'Heat milk and sugar until steaming'),
(107, 36, 2, 'Whisk in eggs and cook until thick'),
(108, 36, 3, 'Stir in vanilla and butter and chill'),
(109, 37, 1, 'Whisk yogurt, sugar, eggs, lemon zest and honey'),
(110, 37, 2, 'Fold in flour and baking powder'),
(111, 37, 3, 'Bake at 175C for 40 minutes'),
(112, 38, 1, 'Boil pasta and make a sauce from tomato, garlic and mushrooms'),
(113, 38, 2, 'Mix in pasta and spinach and pour into a dish'),
(114, 38, 3, 'Top with cheese and bake at 190C for 20 minutes'),
(115, 39, 1, 'Pan-sear salmon and flake it'),
(116, 39, 2, 'Cook rice and grate the carrot'),
(117, 39, 3, 'Assemble bowls with avocado and a soy-ginger drizzle'),
(118, 40, 1, 'Cream butter and sugar, then beat in the egg'),
(119, 40, 2, 'Fold in oats, flour and baking powder'),
(120, 40, 3, 'Bake spoonfuls at 175C for 12 minutes');

-- Recipe_Ingredient (229 rows)
INSERT INTO Recipe_Ingredient (recipe_id, ingredient_id, quantity) VALUES
(1, 2, 200.0),
(1, 1, 2.0),
(1, 3, 300.0),
(1, 4, 30.0),
(1, 5, 25.0),
(1, 39, 2.0),
(2, 1, 3.0),
(2, 16, 40.0),
(2, 4, 10.0),
(2, 6, 0.5),
(2, 7, 0.25),
(3, 30, 80.0),
(3, 3, 200.0),
(3, 32, 60.0),
(3, 31, 1.0),
(3, 29, 1.0),
(4, 34, 2.0),
(4, 33, 1.0),
(4, 23, 0.5),
(4, 6, 0.25),
(4, 7, 0.25),
(5, 14, 250.0),
(5, 13, 400.0),
(5, 10, 1.0),
(5, 9, 3.0),
(5, 11, 4.0),
(5, 8, 2.0),
(5, 6, 1.0),
(6, 14, 250.0),
(6, 11, 5.0),
(6, 9, 2.0),
(6, 24, 10.0),
(6, 17, 30.0),
(6, 8, 2.0),
(7, 12, 400.0),
(7, 21, 2.0),
(7, 20, 1.0),
(7, 25, 3.0),
(7, 26, 10.0),
(7, 9, 2.0),
(7, 15, 200.0),
(8, 15, 300.0),
(8, 20, 1.0),
(8, 10, 1.0),
(8, 25, 2.0),
(8, 9, 2.0),
(8, 26, 5.0),
(8, 8, 1.0),
(9, 11, 6.0),
(9, 10, 1.0),
(9, 9, 2.0),
(9, 8, 2.0),
(9, 6, 1.0),
(9, 24, 8.0),
(10, 12, 300.0),
(10, 20, 2.0),
(10, 10, 1.0),
(10, 14, 100.0),
(10, 6, 1.0),
(10, 7, 0.5),
(11, 27, 400.0),
(11, 11, 2.0),
(11, 10, 0.5),
(11, 23, 1.0),
(11, 8, 2.0),
(11, 6, 0.5),
(12, 1, 6.0),
(12, 18, 100.0),
(12, 22, 150.0),
(12, 16, 50.0),
(12, 8, 1.0),
(12, 6, 0.5),
(13, 13, 400.0),
(13, 40, 8.0),
(13, 10, 1.0),
(13, 11, 2.0),
(13, 16, 60.0),
(13, 6, 1.0),
(14, 40, 6.0),
(14, 27, 300.0),
(14, 33, 2.0),
(14, 11, 2.0),
(14, 23, 1.0),
(14, 6, 0.5),
(15, 34, 4.0),
(15, 16, 80.0),
(15, 4, 20.0),
(16, 35, 400.0),
(16, 23, 1.0),
(16, 9, 3.0),
(16, 8, 2.0),
(16, 6, 0.5),
(16, 7, 0.5),
(17, 36, 300.0),
(17, 14, 250.0),
(17, 9, 4.0),
(17, 8, 2.0),
(17, 23, 1.0),
(17, 17, 30.0),
(18, 19, 6.0),
(18, 8, 2.0),
(18, 9, 2.0),
(18, 6, 1.0),
(18, 7, 0.5),
(19, 19, 6.0),
(19, 4, 50.0),
(19, 3, 100.0),
(19, 6, 1.0),
(20, 29, 3.0),
(20, 2, 250.0),
(20, 5, 150.0),
(20, 4, 80.0),
(20, 1, 2.0),
(20, 39, 2.0),
(20, 38, 1.0),
(21, 37, 50.0),
(21, 2, 100.0),
(21, 5, 200.0),
(21, 4, 115.0),
(21, 1, 2.0),
(21, 38, 1.0),
(22, 29, 2.0),
(22, 3, 250.0),
(22, 32, 100.0),
(22, 31, 1.0),
(22, 30, 30.0),
(23, 27, 400.0),
(23, 11, 3.0),
(23, 10, 1.0),
(23, 9, 3.0),
(23, 26, 10.0),
(23, 18, 80.0),
(23, 15, 200.0),
(24, 28, 300.0),
(24, 21, 2.0),
(24, 20, 1.0),
(24, 25, 3.0),
(24, 26, 8.0),
(24, 9, 2.0),
(25, 15, 300.0),
(25, 22, 250.0),
(25, 10, 1.0),
(25, 9, 2.0),
(25, 17, 50.0),
(25, 4, 30.0),
(26, 15, 300.0),
(26, 12, 250.0),
(26, 1, 2.0),
(26, 20, 1.0),
(26, 25, 3.0),
(26, 9, 2.0),
(27, 12, 500.0),
(27, 25, 3.0),
(27, 31, 2.0),
(27, 9, 3.0),
(27, 26, 10.0),
(28, 12, 500.0),
(28, 17, 40.0),
(28, 9, 3.0),
(28, 8, 2.0),
(28, 4, 20.0),
(28, 7, 0.5),
(29, 21, 4.0),
(29, 13, 300.0),
(29, 15, 150.0),
(29, 11, 2.0),
(29, 16, 60.0),
(29, 10, 1.0),
(30, 18, 150.0),
(30, 23, 1.0),
(30, 8, 2.0),
(30, 11, 1.0),
(30, 33, 1.0),
(30, 6, 0.5),
(31, 32, 200.0),
(31, 30, 40.0),
(31, 31, 1.0),
(31, 29, 1.0),
(32, 1, 3.0),
(32, 34, 2.0),
(32, 4, 15.0),
(32, 3, 30.0),
(32, 6, 0.25),
(33, 40, 2.0),
(33, 16, 100.0),
(33, 21, 0.5),
(33, 10, 0.25),
(34, 13, 450.0),
(34, 34, 2.0),
(34, 10, 1.0),
(34, 11, 1.0),
(34, 16, 40.0),
(34, 6, 1.0),
(35, 12, 800.0),
(35, 19, 4.0),
(35, 20, 3.0),
(35, 8, 2.0),
(35, 9, 4.0),
(35, 6, 1.5),
(36, 3, 500.0),
(36, 5, 80.0),
(36, 1, 2.0),
(36, 38, 1.0),
(36, 4, 15.0),
(37, 2, 200.0),
(37, 5, 150.0),
(37, 32, 150.0),
(37, 1, 2.0),
(37, 23, 1.0),
(37, 39, 2.0),
(37, 31, 2.0),
(38, 14, 300.0),
(38, 11, 4.0),
(38, 18, 100.0),
(38, 22, 150.0),
(38, 16, 100.0),
(38, 9, 2.0),
(39, 35, 300.0),
(39, 15, 250.0),
(39, 33, 1.0),
(39, 25, 2.0),
(39, 20, 1.0),
(39, 26, 5.0),
(40, 30, 150.0),
(40, 2, 120.0),
(40, 4, 115.0),
(40, 5, 100.0),
(40, 1, 1.0),
(40, 39, 1.0);

-- Recipe_Category (121 rows)
INSERT INTO Recipe_Category (recipe_id, category_id) VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 17),
(3, 1),
(3, 26),
(4, 1),
(4, 17),
(5, 4),
(5, 11),
(5, 22),
(6, 4),
(6, 11),
(6, 22),
(6, 32),
(7, 4),
(7, 13),
(7, 17),
(8, 13),
(8, 23),
(8, 30),
(9, 8),
(9, 3),
(9, 20),
(10, 8),
(10, 20),
(10, 27),
(11, 9),
(11, 3),
(11, 19),
(11, 15),
(12, 2),
(12, 1),
(12, 19),
(13, 4),
(13, 12),
(13, 32),
(14, 12),
(14, 3),
(14, 19),
(15, 24),
(15, 3),
(15, 25),
(16, 4),
(16, 21),
(16, 19),
(16, 28),
(17, 22),
(17, 21),
(17, 4),
(18, 10),
(18, 30),
(19, 10),
(19, 20),
(19, 29),
(20, 18),
(20, 5),
(20, 6),
(21, 5),
(21, 18),
(22, 1),
(22, 6),
(22, 17),
(23, 14),
(23, 4),
(23, 27),
(24, 13),
(24, 4),
(24, 17),
(25, 11),
(25, 23),
(25, 4),
(26, 13),
(26, 23),
(26, 32),
(27, 4),
(27, 13),
(27, 26),
(28, 4),
(28, 11),
(28, 28),
(29, 4),
(29, 20),
(30, 9),
(30, 19),
(30, 17),
(31, 1),
(31, 6),
(31, 5),
(32, 1),
(32, 17),
(32, 25),
(33, 12),
(33, 3),
(33, 25),
(33, 7),
(34, 16),
(34, 4),
(34, 31),
(35, 4),
(35, 29),
(35, 20),
(36, 5),
(37, 5),
(37, 18),
(37, 29),
(38, 22),
(38, 4),
(38, 20),
(39, 21),
(39, 23),
(39, 19),
(39, 3),
(40, 18),
(40, 5),
(40, 6),
(19, 33), 
(35, 33), 
(35, 34), 
(40, 35), 
(22, 40); 


-- Favorite (80 rows)
INSERT INTO Favorite (user_id, recipe_id) VALUES
(1, 2),
(2, 38),
(3, 30),
(3, 31),
(3, 33),
(3, 38),
(4, 33),
(5, 7),
(5, 10),
(5, 11),
(5, 26),
(6, 25),
(7, 4),
(8, 24),
(11, 30),
(12, 11),
(12, 30),
(13, 2),
(13, 5),
(14, 2),
(14, 37),
(15, 1),
(15, 31),
(16, 6),
(16, 15),
(16, 22),
(16, 26),
(16, 34),
(17, 17),
(17, 19),
(18, 22),
(18, 30),
(18, 39),
(20, 34),
(21, 7),
(21, 31),
(21, 38),
(23, 10),
(23, 15),
(23, 35),
(24, 5),
(25, 2),
(27, 7),
(27, 11),
(27, 27),
(27, 34),
(28, 17),
(28, 35),
(28, 38),
(29, 11),
(29, 14),
(29, 23),
(29, 38),
(30, 11),
(30, 14),
(30, 30),
(30, 34),
(30, 38),
(31, 27),
(31, 33),
(32, 25),
(32, 30),
(32, 37),
(33, 2),
(33, 39),
(34, 6),
(34, 27),
(34, 35),
(34, 37),
(35, 21),
(35, 27),
(37, 13),
(37, 14),
(37, 15),
(38, 10),
(39, 20),
(39, 30),
(39, 33),
(40, 1),
(40, 5);


-- =====================================================================
-- 3. VIEWS
-- =====================================================================

-- View 1: One row per recipe combining core data, owner name, total
-- time, categories, ingredient count, and step count.
-- Use for Browsing, searching, or filtering recipes
-- Goal: Show a view of every recipe.
CREATE OR REPLACE VIEW vw_recipe_overview AS
SELECT r.recipe_id,
       r.title,
       u.name                         AS owner,
       r.dietary_type,
       r.prep_time + r.cook_time      AS total_minutes,
       r.allergen_warning,
       r.is_shared,
       (SELECT GROUP_CONCAT(c.name ORDER BY c.name SEPARATOR ', ')
          FROM Recipe_Category rc
          JOIN Category c ON c.category_id = rc.category_id
         WHERE rc.recipe_id = r.recipe_id) AS categories,
       (SELECT COUNT(*) FROM Recipe_Ingredient ri WHERE ri.recipe_id = r.recipe_id) AS ingredient_count,
       (SELECT COUNT(*) FROM Recipe_Step s WHERE s.recipe_id = r.recipe_id)         AS step_count
FROM Recipe r
JOIN `User` u ON u.user_id = r.user_id;

-- View 2: recipes paired with its linked ingredients, quantities,
--   and measurement units.
-- Useful for: looking up ingredients for a single recipe or aggregating
--   quantities across multiple recipes to build a shopping list.
-- Goal: show recipe-to-ingredient measurements.
CREATE OR REPLACE VIEW vw_recipe_ingredients AS
SELECT r.recipe_id,
       r.title,
       i.name     AS ingredient,
       ri.quantity,
       i.unit
FROM Recipe r
JOIN Recipe_Ingredient ri ON ri.recipe_id = r.recipe_id
JOIN Ingredient i         ON i.ingredient_id = ri.ingredient_id;

-- View 3:  each user's bookmarked/favorited recipes along with dietary
--   type and combined prep + cook time.
-- Useful for: viewing a user's saved recipes or filtering favorites
--   by dietary preference or cooking time.
-- Goal: lookups of favorited recipes per user.
CREATE OR REPLACE VIEW vw_user_favorites AS
SELECT u.user_id,
       u.name                    AS user_name,
       r.recipe_id,
       r.title,
       r.dietary_type,
       r.prep_time + r.cook_time AS total_minutes
FROM Favorite f
JOIN `User` u  ON u.user_id = f.user_id
JOIN Recipe r  ON r.recipe_id = f.recipe_id;

-- View 4: Every recipe accessible to each household—either created by
--   a member of that household or marked as shared (`is_shared = 1`)—labeled
--   by source ('Own household' vs. 'Shared by others').
-- Useful for: show a household's meal-planning catalog,
--   separate household recipes from other recipes.
-- Goal: show the  set of recipes visible to each household and where each comes from.
CREATE OR REPLACE VIEW vw_household_visible_recipes AS
SELECT h.household_id,
       h.household_name,
       r.recipe_id,
       r.title,
       owner.name AS owner,
       CASE
         WHEN owner.household_id = h.household_id THEN 'Own household'
         ELSE 'Shared by others'
       END AS source
FROM Household h
JOIN Recipe r      ON TRUE
JOIN `User` owner  ON owner.user_id = r.user_id
WHERE owner.household_id = h.household_id OR r.is_shared = 1;

-- View 5: individual cooking steps (`step_number` and `instruction`)
--   joined to each recipe's ID and title in step order.
-- Useful for: cooking instructions for a specific
--   recipe without rewriting the `Recipe` and `Recipe_Step` join
-- Goal: show instructions per recipe.
CREATE OR REPLACE VIEW vw_recipe_steps_ordered AS
SELECT r.recipe_id,
       r.title AS recipe_title,
       s.step_id,
       s.step_number,
       s.instruction
FROM Recipe r
JOIN Recipe_Step s
    ON r.recipe_id = s.recipe_id
ORDER BY r.recipe_id, s.step_number;

-- View 6: each category in `Category` paired with the count of recipes
--   assigned to it (including `0` for unused categories).
-- Useful for: Checking category distribution, spotting popular tags, 
--   verifying if categories have linked recipes.
-- Goal: show recipe counts across categories using a LEFT JOIN.
CREATE OR REPLACE VIEW vw_category_popularity AS
SELECT c.category_id,
       c.name AS category_name,
       COUNT(rc.recipe_id) AS recipe_count
FROM Category c
LEFT JOIN Recipe_Category rc
    ON c.category_id = rc.category_id
GROUP BY c.category_id, c.name;

-- View 7: each ingredient in `Ingredient`, the unit and
--   the number of recipes that use it
-- Useful for: find ingredients, planning pantry stock.
-- Goal: track ingredient use counts across recipes.
CREATE OR REPLACE VIEW vw_ingredient_usage AS
SELECT i.ingredient_id,
       i.name AS ingredient_name,
       i.unit,
       COUNT(ri.recipe_id) AS recipe_count
FROM Ingredient i
LEFT JOIN Recipe_Ingredient ri
    ON i.ingredient_id = ri.ingredient_id
GROUP BY i.ingredient_id, i.name, i.unit;

-- View 8: household details (`household_id`, `household_name`) joined
--   with household member's user info (`user_id`, `member_name`, `email`, `role`).
-- Useful for: show who belongs to each household, checking roles
-- Goal: show a roster of members in a household.
CREATE OR REPLACE VIEW vw_household_members AS
SELECT h.household_id,
       h.household_name,
       u.user_id,
       u.name AS member_name,
       u.email,
       u.role
FROM Household h
JOIN `User` u
    ON h.household_id = u.household_id;

-- =====================================================================
-- 4. SAMPLE QUERIES
-- =====================================================================

-- Q1 (Part 2, question 1): Find vegetarian/vegan recipes that use eggs and take under 30 minutes.
-- Goal: Find quick plant-forward recipes that include eggs.
-- Why it is useful: Helps cooks find fast vegetarian/vegan egg dishes for meal prep or quick meals.
-- What it is doing: Inner-joins Ingredient -> Recipe_Ingredient -> Recipe, filters by ingredient name,
--   dietary_type, and total time (< 30 minutes), and orders by duration and title.
SELECT r.recipe_id, r.title, r.dietary_type, r.prep_time + r.cook_time AS total_minutes
FROM Ingredient i
JOIN Recipe_Ingredient ri ON ri.ingredient_id = i.ingredient_id
JOIN Recipe r             ON r.recipe_id = ri.recipe_id
WHERE i.name = 'Eggs'
  AND r.dietary_type IN ('Vegetarian','Vegan')
  AND r.prep_time + r.cook_time < 30
ORDER BY total_minutes, r.title;

-- Q2 (Part 2, question 2): Favorites of user 1 (Sara Ahmed) that are vegetarian/vegan and under 30 minutes.
-- Goal: Filter one specific user's saved favorites by diet and prep/cook time.
-- Why it is useful: Lets a user quickly pick a fast, diet-friendly meal from their own favorites list.
-- What it is doing: Joins User -> Favorite -> Recipe for user_id = 1, filters on dietary_type and
--   total time (< 30 minutes), and sorts shortest-first.
SELECT u.name, r.title, r.dietary_type, r.prep_time + r.cook_time AS total_minutes
FROM `User` u
JOIN Favorite f ON f.user_id = u.user_id
JOIN Recipe r   ON r.recipe_id = f.recipe_id
WHERE u.user_id = 1
  AND r.dietary_type IN ('Vegetarian','Vegan')
  AND r.prep_time + r.cook_time < 30
ORDER BY total_minutes;

-- Q3: Full recipe card for Banana Bread: ingredients with quantities (uses View 2).
-- Goal: Look up every ingredient, quantity, and unit needed for 'Banana Bread'.
-- Why it is useful: Gives a clean ingredient checklist without rewriting joins to Recipe_Ingredient and Ingredient.
-- What it is doing: Queries vw_recipe_ingredients filtered by title = 'Banana Bread' and sorted alphabetically.
SELECT title, ingredient, quantity, unit
FROM vw_recipe_ingredients
WHERE title = 'Banana Bread'
ORDER BY ingredient;

-- Q4: Step-by-step instructions for Banana Bread, in order.
-- Goal: Retrieve cooking instructions for 'Banana Bread' in exact execution order.
-- Why it is useful: Ensures steps appear sequentially rather than by arbitrary storage order.
-- What it is doing: Joins Recipe -> Recipe_Step on recipe_id, filters by recipe title, and orders by step_number.
SELECT r.title, s.step_number, s.instruction
FROM Recipe r
JOIN Recipe_Step s ON s.recipe_id = r.recipe_id
WHERE r.title = 'Banana Bread'
ORDER BY s.step_number;

-- Q5: Number of recipes in each category (GROUP BY + HAVING), most popular first.
-- Goal: List categories that have at least 3 linked recipes, ordered from most to least popular.
-- Why it is useful: Highlights well-populated categories and demonstrates GROUP BY paired with HAVING.
-- What it is doing: Joins Category -> Recipe_Category, counts recipes per category, filters with
--   HAVING COUNT(*) >= 3, and sorts descending by count.
SELECT c.name AS category, COUNT(rc.recipe_id) AS recipe_count
FROM Category c
JOIN Recipe_Category rc ON rc.category_id = c.category_id
GROUP BY c.category_id, c.name
HAVING COUNT(rc.recipe_id) >= 3
ORDER BY recipe_count DESC, c.name;

-- Q6: The 10 most commonly used ingredients across all recipes.
-- Goal: Rank the top 10 ingredients by how many recipes include them.
-- Why it is useful: Identifies pantry staples and high-demand ingredients across the catalog.
-- What it is doing: Joins Ingredient -> Recipe_Ingredient, groups by ingredient, counts usages,
--   orders descending, and limits to 10 rows.
SELECT i.name, i.unit, COUNT(*) AS used_in_recipes
FROM Ingredient i
JOIN Recipe_Ingredient ri ON ri.ingredient_id = i.ingredient_id
GROUP BY i.ingredient_id, i.name, i.unit
ORDER BY used_in_recipes DESC, i.name
LIMIT 10;

-- Q7: The 10 most favorited recipes, with their owner.
-- Goal: Find the top 10 most favorited recipes along with who created each one.
-- Why it is useful: Surfaces popular recipes and credits their owners.
-- What it is doing: Joins Recipe -> User and Recipe -> Favorite, groups by recipe and owner, counts
--   favorites, orders descending, and limits to 10 rows.
SELECT r.title, u.name AS owner, COUNT(f.user_id) AS times_favorited
FROM Recipe r
JOIN `User` u     ON u.user_id = r.user_id
JOIN Favorite f   ON f.recipe_id = r.recipe_id
GROUP BY r.recipe_id, r.title, u.name
ORDER BY times_favorited DESC, r.title
LIMIT 10;

-- Q8: Allergy filter: recipes that do NOT mention dairy or gluten, with category (uses View 1).
-- Goal: Exclude recipes whose allergen_warning mentions 'dairy' or 'gluten'.
-- Why it is useful: Helps screen out common allergen text quickly while keeping category labels visible.
-- What it is doing: Queries vw_recipe_overview using NOT LIKE pattern filters on allergen_warning.
SELECT title, dietary_type, allergen_warning, categories
FROM vw_recipe_overview
WHERE allergen_warning NOT LIKE '%dairy%'
  AND allergen_warning NOT LIKE '%gluten%'
ORDER BY title;

-- Q9: Recipes the Ahmed household (household 1) can see: its own plus shared recipes (uses View 4).
-- Goal: List all recipes visible to household_id = 1 and show whether each is own or shared.
-- Why it is useful: Supports household meal planning by separating internal recipes from shared ones.
-- What it is doing: Queries vw_household_visible_recipes for household_id = 1, ordered by source and title.
SELECT title, owner, source
FROM vw_household_visible_recipes
WHERE household_id = 1
ORDER BY source, title;

-- Q10: Shopping-list style totals: combined ingredient quantities for three chosen recipes.
-- Goal: Sum required ingredient quantities across 'Spaghetti Bolognese', 'Beef Tacos', and 'Chickpea Salad'.
-- Why it is useful: Turns a multi-meal plan into a combined grocery quantity list per ingredient.
-- What it is doing: Joins Recipe -> Recipe_Ingredient -> Ingredient, filters to the three titles,
--   and sums ri.quantity grouped by ingredient and unit.
SELECT i.name, SUM(ri.quantity) AS total_quantity, i.unit
FROM Recipe r
JOIN Recipe_Ingredient ri ON ri.recipe_id = r.recipe_id
JOIN Ingredient i         ON i.ingredient_id = ri.ingredient_id
WHERE r.title IN ('Spaghetti Bolognese','Beef Tacos','Chickpea Salad')
GROUP BY i.ingredient_id, i.name, i.unit
ORDER BY i.name;

-- Q11: Data-quality check: recipes with no steps or no ingredients (should return 0 rows).
-- Goal: Detect incomplete recipes missing entries in Recipe_Step or Recipe_Ingredient.
-- Why it is useful: Audit check on data and future inserts.
-- What it is doing: Uses LEFT JOINs to Recipe_Step and Recipe_Ingredient and filters for NULL matches
--   (the LEFT JOIN anti-pattern).
SELECT r.recipe_id, r.title
FROM Recipe r
LEFT JOIN Recipe_Step s        ON s.recipe_id = r.recipe_id
LEFT JOIN Recipe_Ingredient ri ON ri.recipe_id = r.recipe_id
WHERE s.step_id IS NULL OR ri.ingredient_id IS NULL;

-- Q12: Browse both views.
-- Goal: Preview sample rows from vw_recipe_overview and vw_user_favorites.
-- Why it is useful: Provides a quick smoke test that both views run cleanly and return expected columns.
-- What it is doing: Runs two standalone SELECT statements—one for the 10 fastest recipes in
--   vw_recipe_overview and one for user_id = 1's favorites in vw_user_favorites.
SELECT * FROM vw_recipe_overview ORDER BY total_minutes LIMIT 10;
SELECT * FROM vw_user_favorites WHERE user_id = 1 ORDER BY title;

-- Q13: All categories with recipe counts, including unused categories (uses vw_category_popularity).
-- Goal: Show every category in the catalog and how many recipes belong to it, including 0s.
-- Why it is useful: Inspect categories—including
--   new or low-count categories
-- What it is doing: Queries vw_category_popularity (built with a LEFT JOIN) and orders by count descending.
SELECT category_name, recipe_count
FROM vw_category_popularity
ORDER BY recipe_count DESC, category_name ASC;

-- Q14: Audit unused ingredients across the catalog (uses vw_ingredient_usage).
-- Goal: Find any ingredients in Ingredient that are not used by any recipe yet.
-- Why it is useful: Helps spot dead/unreferenced ingredients or plan new recipes around unused items.
-- What it is doing: Queries vw_ingredient_usage where recipe_count = 0, ordered alphabetically.
SELECT ingredient_name, unit, recipe_count
FROM vw_ingredient_usage
WHERE recipe_count = 0
ORDER BY ingredient_name ASC;

-- Q15: Household roster check across all households (uses vw_household_members).
-- Goal: List all households and their assigned users
-- Why it is useful: Verifies that every household has linked members and shows each member's role.
-- What it is doing: Queries vw_household_members and orders by household_id and member_name.
SELECT household_id, household_name, user_id, member_name, role
FROM vw_household_members
ORDER BY household_id ASC, member_name ASC;

-- Q16: Find recipes that can be made using a specific set of on-hand ingredients.
-- Goal: Find recipes whose required ingredients are all present in a given list of available ingredients.
-- Why it is useful: Answers "what can I cook with what I already have on hand?" using the existing
--   Recipe, Recipe_Ingredient, and Ingredient tables.
-- What it is doing: Joins Recipe -> Recipe_Ingredient -> Ingredient, counts total ingredients per recipe,
--   counts how many match the available list via CASE WHEN, and uses HAVING to keep complete matches.
SELECT r.recipe_id,
       r.title,
       r.dietary_type,
       r.prep_time + r.cook_time AS total_minutes,
       COUNT(ri.ingredient_id) AS total_ingredients_needed,
       SUM(CASE WHEN i.name IN ('Eggs', 'Flour', 'Milk', 'Butter', 'Sugar') THEN 1 ELSE 0 END) AS matching_ingredients
FROM Recipe r
JOIN Recipe_Ingredient ri ON ri.recipe_id = r.recipe_id
JOIN Ingredient i         ON i.ingredient_id = ri.ingredient_id
GROUP BY r.recipe_id, r.title, r.dietary_type, total_minutes
HAVING COUNT(ri.ingredient_id) = SUM(CASE WHEN i.name IN ('Eggs', 'Flour', 'Milk', 'Butter', 'Sugar') THEN 1 ELSE 0 END)
ORDER BY total_minutes ASC, r.title ASC;

-- Q17: Users with zero favorited recipes.
-- Goal: Identify users who have not saved any recipes to Favorite yet.
-- Why it is useful: Shows user engagement gaps.
-- What it is doing: Left-joins User to Favorite on user_id and filters with WHERE f.recipe_id IS NULL.
SELECT u.user_id, u.name, u.email, u.household_id
FROM `User` u
LEFT JOIN Favorite f ON f.user_id = u.user_id
WHERE f.recipe_id IS NULL
ORDER BY u.user_id ASC;

-- =====================================================================
-- 5. CONSTRAINT TESTS (each statement below is EXPECTED TO FAIL)
-- Run them one at a time to show the constraints work.
-- =====================================================================
-- Duplicate email (UNIQUE):
--   INSERT INTO `User` (name,email,role,household_id) VALUES ('Test','sara.ahmed@example.com','Home Cook',1);
-- Household that does not exist (FOREIGN KEY):
--   INSERT INTO `User` (name,email,role,household_id) VALUES ('Test','t@example.com','Home Cook',999);
-- Negative cooking time (CHECK):
--   INSERT INTO Recipe (user_id,title,prep_time,cook_time,dietary_type) VALUES (1,'Bad',-5,10,'Vegan');
-- Invalid dietary type (CHECK):
--   INSERT INTO Recipe (user_id,title,prep_time,cook_time,dietary_type) VALUES (1,'Bad',5,10,'Carnivore');
-- Same favorite twice (composite PRIMARY KEY):
--   INSERT INTO Favorite (user_id,recipe_id) SELECT user_id,recipe_id FROM Favorite LIMIT 1;
