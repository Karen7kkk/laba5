-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Дек 05 2026 г., 10:44
-- Версия сервера: 10.4.28-MariaDB
-- Версия PHP: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `service_desk_laba5`
--

DELIMITER $$
--
-- Процедуры
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `backup_records` ()   BEGIN
    -- Объявляем переменные для хранения данных из каждой строки
    DECLARE v_work_type_id VARCHAR(7);
    DECLARE v_report_month DATE;
    DECLARE v_request_type_id VARCHAR(1);
    DECLARE v_quantity INT;
    DECLARE v_employee_id VARCHAR(6);
    DECLARE done INT DEFAULT FALSE;
    
    -- Объявляем курсор — он будет "ходить" по всем записям таблицы records
    DECLARE cur_records CURSOR FOR 
        SELECT work_type_id, report_month, request_type_id, quantity, employee_id
        FROM records;
    
    -- Объявляем обработчик: когда курсор дойдёт до конца, переменная done станет TRUE
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Открываем курсор (начинаем чтение)
    OPEN cur_records;
    
    -- Начинаем цикл
    read_loop: LOOP
        -- Читаем одну строку из курсора и сохраняем в переменные
        FETCH cur_records INTO v_work_type_id, v_report_month, v_request_type_id, v_quantity, v_employee_id;
        
        -- Если достигли конца данных, выходим из цикла
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Вставляем прочитанную строку в таблицу резервной копии
        INSERT INTO records_backup (work_type_id, report_month, request_type_id, quantity, employee_id)
        VALUES (v_work_type_id, v_report_month, v_request_type_id, v_quantity, v_employee_id);
    END LOOP;
    
    -- Закрываем курсор
    CLOSE cur_records;
    
    -- Выводим сообщение о завершении
    SELECT CONCAT('Резервное копирование завершено. Скопировано записей: ', 
                  (SELECT COUNT(*) FROM records_backup)) AS Result;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `CalculateAndSaveStats` ()   BEGIN
    -- Объявляем локальные переменные для хранения промежуточных результатов
    DECLARE v_total INT;
    DECLARE v_avg DECIMAL(10,2);
    DECLARE v_max INT;
    DECLARE v_min INT;

    -- Рассчитываем статистику и сохраняем в переменные
    SELECT 
        SUM(quantity), 
        ROUND(AVG(quantity), 2), 
        MAX(quantity), 
        MIN(quantity)
    INTO 
        v_total, 
        v_avg, 
        v_max, 
        v_min
    FROM records;

    -- Вставляем полученные данные в таблицу monthly_stats с текущей датой
    INSERT INTO monthly_stats (total_quantity, avg_quantity, max_quantity, min_quantity)
    VALUES (v_total, v_avg, v_max, v_min);

    -- Выводим сообщение об успешном выполнении (опционально)
    SELECT 'Статистика успешно рассчитана и сохранена!' AS Result;
END$$

--
-- Функции
--
CREATE DEFINER=`root`@`localhost` FUNCTION `GetCountByWorkType` (`p_work_type` VARCHAR(7)) RETURNS INT(11) DETERMINISTIC READS SQL DATA BEGIN
    DECLARE v_count INT;

    -- Считаем количество строк, где work_type_id совпадает с переданным параметром
    SELECT COUNT(*) 
    INTO v_count 
    FROM records 
    WHERE work_type_id = p_work_type;

    -- Возвращаем результат
    RETURN v_count;
END$$

DELIMITER ;

--
-- Структура таблицы `employees`
--

CREATE TABLE `employees` (
  `employee_id` varchar(6) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `position` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `employees`
--

INSERT INTO `employees` (`employee_id`, `full_name`, `position`) VALUES
('000201', 'Сидоров И.И.', 'Инженер'),
('000202', 'Кузнецов П.С.', 'Старший инженер'),
('000203', 'Морозов А.В.', 'Инженер'),
('000204', 'Волкова Е.С.', 'Ведущий инженер'),
('000205', 'Новиков Д.К.', 'Инженер');

--
-- Структура таблицы `it_tickets_clean`
--

CREATE TABLE `it_tickets_clean` (
  `ticket_id` int(11) NOT NULL,
  `section_name` varchar(100) DEFAULT NULL,
  `request_type` varchar(20) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `report_date` date DEFAULT NULL,
  `employee_name` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `it_tickets_clean`
--

INSERT INTO `it_tickets_clean` (`ticket_id`, `section_name`, `request_type`, `quantity`, `report_date`, `employee_name`) VALUES
(1, 'Аппаратное обеспечение', 'Плановая', 120, '2025-11-01', 'Сидоров И.И.'),
(2, 'Аппаратное обеспечение', 'Экстренная', 85, '2025-11-01', 'Сидоров И.И.'),
(3, 'Аппаратное обеспечение', 'Плановая', 135, '2025-12-01', 'Сидоров И.И.'),
(4, 'Аппаратное обеспечение', 'Экстренная', 92, '2025-12-01', 'Сидоров И.И.'),
(5, 'Аппаратное обеспечение', 'Плановая', 45, '2025-12-01', 'Сидоров И.И.'),
(6, 'Аппаратное обеспечение', 'Экстренная', 30, '2025-12-01', 'Сидоров И.И.'),
(7, 'Программное обеспечение', 'Плановая', 310, '2025-12-01', 'Кузнецов П.С.'),
(8, 'Программное обеспечение', 'Экстренная', 180, '2025-12-01', 'Кузнецов П.С.'),
(9, 'Программное обеспечение', 'Плановая', 220, '2025-12-01', 'Кузнецов П.С.'),
(10, 'Сетевая инфраструктура', 'Плановая', 95, '2025-12-01', 'Морозов А.В.'),
(11, 'Сетевая инфраструктура', 'Экстренная', 60, '2025-12-01', 'Морозов А.В.'),
(12, 'Периферийное оборудование', 'Плановая', 150, '2025-12-01', 'Волкова Е.С.'),
(13, 'Периферийное оборудование', 'Экстренная', 45, '2025-12-01', 'Волкова Е.С.'),
(14, 'Консультации пользователей', 'Плановая', 450, '2025-12-01', 'Кузнецов П.С.'),
(15, 'Консультации пользователей', 'Экстренная', 35, '2025-12-01', 'Новиков Д.К.'),
(16, 'Аппаратное обеспечение', 'Плановая', 110, '2026-01-01', 'Сидоров И.И.'),
(17, 'Аппаратное обеспечение', 'Экстренная', 95, '2026-01-01', 'Сидоров И.И.'),
(18, 'Программное обеспечение', 'Плановая', 280, '2026-01-01', 'Кузнецов П.С.'),
(19, 'Программное обеспечение', 'Экстренная', 165, '2026-01-01', 'Кузнецов П.С.'),
(20, 'Сетевая инфраструктура', 'Плановая', 88, '2026-01-01', 'Морозов А.В.'),
(21, 'Сетевая инфраструктура', 'Экстренная', 72, '2026-01-01', 'Морозов А.В.'),
(22, 'Периферийное оборудование', 'Плановая', 140, '2026-01-01', 'Волкова Е.С.'),
(23, 'Периферийное оборудование', 'Экстренная', 50, '2026-01-01', 'Волкова Е.С.'),
(24, 'Консультации пользователей', 'Плановая', 420, '2026-01-01', 'Кузнецов П.С.'),
(25, 'Консультации пользователей', 'Экстренная', 5000, '2026-01-01', 'Новиков Д.К.');

--
-- Структура таблицы `it_tickets_raw`
--

CREATE TABLE `it_tickets_raw` (
  `ticket_id` int(11) DEFAULT NULL,
  `section_name` varchar(100) DEFAULT NULL,
  `request_type` varchar(20) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `report_date` varchar(10) DEFAULT NULL,
  `employee_name` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `it_tickets_raw`
--

INSERT INTO `it_tickets_raw` (`ticket_id`, `section_name`, `request_type`, `quantity`, `report_date`, `employee_name`) VALUES
(1, 'Аппаратное обеспечение', 'Плановая', 120, '01.11.2025', 'Сидоров И.И.'),
(2, 'Аппаратное обеспечение', 'Экстренная', 85, '01.11.2025', 'Сидоров И.И.'),
(3, 'Аппаратное обеспечение', 'Плановая', 135, '01.12.2025', 'Сидоров И.И.'),
(4, 'Аппаратное обеспечение', 'Экстренная', 92, '01.12.2025', 'Сидоров И.И.'),
(5, 'Аппаратное обеспечение', 'Плановая', 45, '01.12.2025', 'Сидоров И.И.'),
(6, 'Аппаратное обеспечение', 'Экстренная', 30, '01.12.2025', 'Сидоров И.И.'),
(7, 'Программное обеспечение', 'Плановая', 310, '01.12.2025', 'Кузнецов П.С.'),
(8, 'Программное обеспечение', 'Экстренная', 180, '01.12.2025', 'Кузнецов П.С.'),
(9, 'Программное обеспечение', 'Плановая', 220, '01.12.2025', 'Кузнецов П.С.'),
(10, 'Сетевая инфраструктура', 'Плановая', 95, '01.12.2025', 'Морозов А.В.'),
(11, 'Сетевая инфраструктура', 'Экстренная', 60, '01.12.2025', 'Морозов А.В.'),
(12, 'Периферийное оборудование', 'Плановая', 150, '01.12.2025', 'Волкова Е.С.'),
(13, 'Периферийное оборудование', 'Экстренная', 45, '01.12.2025', 'Волкова Е.С.'),
(14, 'Консультации пользователей', 'Плановая', 450, '01.12.2025', 'Кузнецов П.С.'),
(15, 'Консультации пользователей', 'Экстренная', 35, '01.12.2025', 'Новиков Д.К.'),
(16, 'Аппаратное обеспечение', 'Плановая', 110, '01.01.2026', 'Сидоров И.И.'),
(17, 'Аппаратное обеспечение', 'Экстренная', 95, '01.01.2026', 'Сидоров И.И.'),
(18, 'Программное обеспечение', 'Плановая', 280, '01.01.2026', 'Кузнецов П.С.'),
(19, 'Программное обеспечение', 'Экстренная', 165, '01.01.2026', 'Кузнецов П.С.'),
(20, 'Сетевая инфраструктура', 'Плановая', 88, '01.01.2026', 'Морозов А.В.'),
(21, 'Сетевая инфраструктура', 'Экстренная', 72, '01.01.2026', 'Морозов А.В.'),
(22, 'Периферийное оборудование', 'Плановая', 140, '01.01.2026', 'Волкова Е.С.'),
(23, 'Периферийное оборудование', 'Экстренная', 50, '01.01.2026', 'Волкова Е.С.'),
(24, 'Консультации пользователей', 'Плановая', 420, '01.01.2026', 'Кузнецов П.С.'),
(25, 'Консультации пользователей', 'Экстренная', 5000, '01.01.2026', 'Новиков Д.К.');

-- --------------------------------------------------------

--
-- Структура таблицы `monthly_stats`
--

CREATE TABLE `monthly_stats` (
  `stat_id` int(11) NOT NULL,
  `calc_date` datetime DEFAULT current_timestamp(),
  `total_quantity` int(11) DEFAULT NULL,
  `avg_quantity` decimal(10,2) DEFAULT NULL,
  `max_quantity` int(11) DEFAULT NULL,
  `min_quantity` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `monthly_stats`
--

INSERT INTO `monthly_stats` (`stat_id`, `calc_date`, `total_quantity`, `avg_quantity`, `max_quantity`, `min_quantity`) VALUES
(1, '2026-11-21 14:29:15', 2079, 138.60, 450, 30);

-- --------------------------------------------------------

--
-- Структура таблицы `records`
--

CREATE TABLE `records` (
  `work_type_id` varchar(7) NOT NULL,
  `report_month` date NOT NULL,
  `request_type_id` varchar(1) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `employee_id` varchar(6) NOT NULL
) ;

--
-- Дамп данных таблицы `records`
--

INSERT INTO `records` (`work_type_id`, `report_month`, `request_type_id`, `quantity`, `employee_id`) VALUES
('АПП-01', '2025-11-01', 'П', 120, '000201'),
('АПП-01', '2025-11-01', 'Э', 85, '000201'),
('АПП-01', '2025-12-01', 'П', 135, '000201'),
('АПП-01', '2025-12-01', 'Э', 92, '000201'),
('АПП-02', '2025-12-01', 'П', 45, '000201'),
('АПП-02', '2025-12-01', 'Э', 30, '000201'),
('КОНС-01', '2025-12-01', 'П', 450, '000202'),
('КОНС-01', '2025-12-01', 'Э', 35, '000205'),
('ПЕРИФ-0', '2025-12-01', 'П', 150, '000204'),
('ПЕРИФ-0', '2025-12-01', 'Э', 45, '000204'),
('ПРОГ-01', '2025-12-01', 'П', 326, '000202'),
('ПРОГ-01', '2025-12-01', 'Э', 180, '000202'),
('ПРОГ-02', '2025-12-01', 'П', 231, '000202'),
('СЕТЬ-01', '2025-12-01', 'П', 95, '000203'),
('СЕТЬ-01', '2025-12-01', 'Э', 60, '000203');

--
-- Триггеры `records`
--
DELIMITER $$
CREATE TRIGGER `trg_after_delete_records` AFTER DELETE ON `records` FOR EACH ROW BEGIN
    DECLARE v_section_id VARCHAR(5);
    
    -- Находим код раздела для удалённой записи
    SELECT wt.section_id INTO v_section_id
    FROM work_types wt
    WHERE wt.work_type_id = OLD.work_type_id;
    
    -- Уменьшаем счётчик на количество удалённых заявок
    UPDATE request_counters
    SET total_requests = total_requests - OLD.quantity,
        last_updated = NOW()
    WHERE section_id = v_section_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_after_insert_records` AFTER INSERT ON `records` FOR EACH ROW BEGIN
    -- Объявляем переменную для хранения кода раздела
    DECLARE v_section_id VARCHAR(5);
    
    -- Находим код раздела для вставленной записи
    SELECT wt.section_id INTO v_section_id
    FROM work_types wt
    WHERE wt.work_type_id = NEW.work_type_id;
    
    -- Увеличиваем счётчик на количество добавленных заявок
    UPDATE request_counters
    SET total_requests = total_requests + NEW.quantity,
        last_updated = NOW()
    WHERE section_id = v_section_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `records_backup`
--

CREATE TABLE `records_backup` (
  `backup_id` int(11) NOT NULL,
  `work_type_id` varchar(7) DEFAULT NULL,
  `report_month` date DEFAULT NULL,
  `request_type_id` varchar(1) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `employee_id` varchar(6) DEFAULT NULL,
  `backup_date` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `records_backup`
--

INSERT INTO `records_backup` (`backup_id`, `work_type_id`, `report_month`, `request_type_id`, `quantity`, `employee_id`, `backup_date`) VALUES
(1, 'АПП-01', '2025-11-01', 'П', 120, '000201', '2026-11-28 14:16:55'),
(2, 'АПП-01', '2025-11-01', 'Э', 85, '000201', '2026-11-28 14:16:55'),
(3, 'АПП-01', '2025-12-01', 'П', 135, '000201', '2026-11-28 14:16:55'),
(4, 'АПП-01', '2025-12-01', 'Э', 92, '000201', '2026-11-28 14:16:55'),
(5, 'АПП-02', '2025-12-01', 'П', 45, '000201', '2026-11-28 14:16:55'),
(6, 'АПП-02', '2025-12-01', 'Э', 30, '000201', '2026-11-28 14:16:55'),
(7, 'КОНС-01', '2025-12-01', 'П', 450, '000202', '2026-11-28 14:16:55'),
(8, 'КОНС-01', '2025-12-01', 'Э', 35, '000205', '2026-11-28 14:16:55'),
(9, 'ПЕРИФ-0', '2025-12-01', 'П', 150, '000204', '2026-11-28 14:16:55'),
(10, 'ПЕРИФ-0', '2025-12-01', 'Э', 45, '000204', '2026-11-28 14:16:55'),
(11, 'ПРОГ-01', '2025-12-01', 'П', 326, '000202', '2026-11-28 14:16:55'),
(12, 'ПРОГ-01', '2025-12-01', 'Э', 180, '000202', '2026-11-28 14:16:55'),
(13, 'ПРОГ-02', '2025-12-01', 'П', 231, '000202', '2026-11-28 14:16:55'),
(14, 'СЕТЬ-01', '2025-12-01', 'П', 95, '000203', '2026-11-28 14:16:55'),
(15, 'СЕТЬ-01', '2025-12-01', 'Э', 60, '000203', '2026-11-28 14:16:55');

-- --------------------------------------------------------

--
-- Структура таблицы `request_counters`
--

CREATE TABLE `request_counters` (
  `counter_id` int(11) NOT NULL,
  `section_id` varchar(5) NOT NULL,
  `total_requests` int(11) DEFAULT 0,
  `last_updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `request_counters`
--

INSERT INTO `request_counters` (`counter_id`, `section_id`, `total_requests`, `last_updated`) VALUES
(1, 'АПП', 0, '2026-11-28 14:19:41'),
(2, 'КОНС', 0, '2026-11-28 13:53:54'),
(3, 'ПЕРИФ', 0, '2026-11-28 13:53:54'),
(4, 'ПРОГ', 0, '2026-11-28 13:53:54'),
(5, 'СЕТЬ', 0, '2026-11-28 13:53:54');

-- --------------------------------------------------------

--
-- Структура таблицы `request_types`
--

CREATE TABLE `request_types` (
  `request_type_id` varchar(1) NOT NULL,
  `name` varchar(20) NOT NULL
) ;

--
-- Дамп данных таблицы `request_types`
--

INSERT INTO `request_types` (`request_type_id`, `name`) VALUES
('П', 'Плановая'),
('Э', 'Экстренная');

-- --------------------------------------------------------

--
-- Структура таблицы `sections`
--

CREATE TABLE `sections` (
  `section_id` varchar(5) NOT NULL,
  `name` varchar(100) NOT NULL,
  `report_line` varchar(4) NOT NULL
) ;

--
-- Дамп данных таблицы `sections`
--

INSERT INTO `sections` (`section_id`, `name`, `report_line`) VALUES
('АПП', 'Аппаратное обеспечение', '1.1'),
('КОНС', 'Консультации пользователей', '1.5'),
('ПЕРИФ', 'Периферийное оборудование', '1.4'),
('ПРОГ', 'Программное обеспечение', '1.2'),
('СЕТЬ', 'Сетевая инфраструктура', '1.3');

--
-- Структура таблицы `work_types`
--

CREATE TABLE `work_types` (
  `work_type_id` varchar(7) NOT NULL,
  `name` varchar(100) NOT NULL,
  `section_id` varchar(5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `work_types`
--

INSERT INTO `work_types` (`work_type_id`, `name`, `section_id`) VALUES
('АПП-01', 'Замена HDD', 'АПП'),
('АПП-02', 'Замена БП', 'АПП'),
('КОНС-01', 'Консультация по ПО', 'КОНС'),
('ПЕРИФ-0', 'Замена картриджа', 'ПЕРИФ'),
('ПРОГ-01', 'Установка ОС', 'ПРОГ'),
('ПРОГ-02', 'Обновление антивируса', 'ПРОГ'),
('СЕТЬ-01', 'Настройка сетевого принтера', 'СЕТЬ');

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `employees`
--
ALTER TABLE `employees`
  ADD PRIMARY KEY (`employee_id`);

--
-- Индексы таблицы `it_tickets_clean`
--
ALTER TABLE `it_tickets_clean`
  ADD PRIMARY KEY (`ticket_id`);

--
-- Индексы таблицы `monthly_stats`
--
ALTER TABLE `monthly_stats`
  ADD PRIMARY KEY (`stat_id`);

--
-- Индексы таблицы `records`
--
ALTER TABLE `records`
  ADD PRIMARY KEY (`work_type_id`,`report_month`,`request_type_id`),
  ADD KEY `fk_records_request_types` (`request_type_id`),
  ADD KEY `fk_records_employees` (`employee_id`);

--
-- Индексы таблицы `records_backup`
--
ALTER TABLE `records_backup`
  ADD PRIMARY KEY (`backup_id`);

--
-- Индексы таблицы `request_counters`
--
ALTER TABLE `request_counters`
  ADD PRIMARY KEY (`counter_id`),
  ADD UNIQUE KEY `section_id` (`section_id`);

--
-- Индексы таблицы `request_types`
--
ALTER TABLE `request_types`
  ADD PRIMARY KEY (`request_type_id`);

--
-- Индексы таблицы `sections`
--
ALTER TABLE `sections`
  ADD PRIMARY KEY (`section_id`);

--
-- Индексы таблицы `work_types`
--
ALTER TABLE `work_types`
  ADD PRIMARY KEY (`work_type_id`),
  ADD KEY `fk_work_types_sections` (`section_id`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `monthly_stats`
--
ALTER TABLE `monthly_stats`
  MODIFY `stat_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT для таблицы `records_backup`
--
ALTER TABLE `records_backup`
  MODIFY `backup_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT для таблицы `request_counters`
--
ALTER TABLE `request_counters`
  MODIFY `counter_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `records`
--
ALTER TABLE `records`
  ADD CONSTRAINT `fk_records_employees` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`employee_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_records_request_types` FOREIGN KEY (`request_type_id`) REFERENCES `request_types` (`request_type_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_records_work_types` FOREIGN KEY (`work_type_id`) REFERENCES `work_types` (`work_type_id`) ON UPDATE CASCADE;

--
-- Ограничения внешнего ключа таблицы `work_types`
--
ALTER TABLE `work_types`
  ADD CONSTRAINT `fk_work_types_sections` FOREIGN KEY (`section_id`) REFERENCES `sections` (`section_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

-- АНАЛИТИКА ДАННЫХ (SELECT)

USE service_desk_laba5;

-- 4.1. Проверка загруженных данных
SELECT COUNT(*) AS total_rows FROM it_tickets_raw;
SELECT * FROM it_tickets_raw LIMIT 10;

-- 4.2. Проверка на пропуски (ISNULL)
SELECT 
    COUNT(*) AS total_rows,
    SUM(ISNULL(ticket_id)) AS null_ticket_id,
    SUM(ISNULL(section_name)) AS null_section,
    SUM(ISNULL(quantity)) AS null_quantity,
    SUM(ISNULL(report_date)) AS null_date,
    SUM(ISNULL(employee_name)) AS null_employee
FROM it_tickets_raw;

-- 4.2.1. Замена NULL через COALESCE
SELECT 
    ticket_id,
    COALESCE(section_name, 'Неизвестный раздел') AS section_name,
    COALESCE(quantity, 0) AS quantity,
    COALESCE(employee_name, 'Неизвестный сотрудник') AS employee_name
FROM it_tickets_raw;

-- 4.3. Обнаружение дубликатов
SELECT 
    ticket_id, section_name, request_type, quantity, report_date, employee_name,
    COUNT(*) AS duplicate_count
FROM it_tickets_raw
GROUP BY ticket_id, section_name, request_type, quantity, report_date, employee_name
HAVING COUNT(*) > 1;

-- 4.4. Унификация справочных данных
SELECT DISTINCT section_name FROM it_tickets_raw ORDER BY section_name;

-- После UPDATE проверяем результат:
SELECT DISTINCT section_name FROM it_tickets_raw ORDER BY section_name;

-- 4.5. Преобразование типов данных (STR_TO_DATE, CAST, REPLACE)
SELECT 
    ticket_id,
    section_name,
    REPLACE(section_name, 'Аппаратн.', 'Аппаратное') AS fixed_name,
    CAST(quantity AS UNSIGNED) AS quantity,
    STR_TO_DATE(report_date, '%d.%m.%Y') AS report_date
FROM it_tickets_raw
LIMIT 10;

-- Проверка чистой таблицы:
SELECT * FROM it_tickets_clean LIMIT 10;

-- 4.6. Проверка на выбросы (среднее ± 2 стандартных отклонения)
SELECT 
    AVG(quantity) AS avg_qty,
    STDDEV(quantity) AS std_qty,
    ROUND(AVG(quantity) + 2 * STDDEV(quantity), 2) AS upper_bound,
    ROUND(AVG(quantity) - 2 * STDDEV(quantity), 2) AS lower_bound
FROM it_tickets_clean;

-- Находим сами выбросы:
SELECT 
    ticket_id, section_name, quantity, report_date
FROM it_tickets_clean
WHERE quantity > (SELECT AVG(quantity) + 2 * STDDEV(quantity) FROM it_tickets_clean)
   OR quantity < (SELECT AVG(quantity) - 2 * STDDEV(quantity) FROM it_tickets_clean);

-- 4.7. Описательные статистики

SELECT 
    AVG(quantity) AS mean_value,
    STDDEV(quantity) AS std_deviation,
    MIN(quantity) AS min_value,
    MAX(quantity) AS max_value,
    COUNT(*) AS total_count
FROM it_tickets_clean;

-- Мода (самое частое значение):
SELECT quantity AS mode_value, COUNT(*) AS frequency
FROM it_tickets_clean
GROUP BY quantity
ORDER BY frequency DESC
LIMIT 1;

-- Медиана через переменные (работает во всех версиях):
SET @row_num = 0;
CREATE TEMPORARY TABLE numbered_data AS
SELECT @row_num := @row_num + 1 AS row_num, quantity
FROM it_tickets_clean ORDER BY quantity;
SET @total_rows = (SELECT COUNT(*) FROM numbered_data);

SELECT AVG(quantity) AS median
FROM numbered_data
WHERE row_num IN (
    FLOOR((@total_rows + 1) / 2),
    CEIL((@total_rows + 1) / 2)
);
DROP TEMPORARY TABLE numbered_data;

-- Квартили Q1 и Q3 через переменные:
SET @row_num = 0;
CREATE TEMPORARY TABLE q_data AS
SELECT @row_num := @row_num + 1 AS rn, quantity
FROM it_tickets_clean ORDER BY quantity;
SET @cnt = (SELECT COUNT(*) FROM q_data);

SELECT 
    (SELECT AVG(quantity) FROM q_data WHERE rn = ROUND(@cnt * 0.25)) AS Q1,
    (SELECT AVG(quantity) FROM q_data WHERE rn = ROUND(@cnt * 0.75)) AS Q3;

DROP TEMPORARY TABLE q_data;

-- 4.8. Ранжирование (DENSE_RANK)

SELECT 
    ticket_id, section_name, quantity,
    DENSE_RANK() OVER (ORDER BY quantity DESC) AS rank_by_qty
FROM it_tickets_clean
ORDER BY rank_by_qty;

-- Ранжирование внутри раздела:
SELECT 
    ticket_id, section_name, quantity,
    DENSE_RANK() OVER (PARTITION BY section_name ORDER BY quantity DESC) AS rank_in_section
FROM it_tickets_clean
ORDER BY section_name, rank_in_section;

-- 4.9. Разбивка на группы (NTILE)

SELECT 
    ticket_id, section_name, quantity,
    NTILE(4) OVER (ORDER BY quantity) AS quartile_group
FROM it_tickets_clean
ORDER BY quartile_group, quantity;

-- 4.10. Смещение (LAG)

SELECT 
    ticket_id, section_name, report_date, quantity,
    LAG(quantity, 1) OVER (PARTITION BY section_name ORDER BY report_date) AS prev_quantity,
    quantity - LAG(quantity, 1) OVER (PARTITION BY section_name ORDER BY report_date) AS change_qty
FROM it_tickets_clean
ORDER BY section_name, report_date;

-- 4.11. Фреймы (ROWS) и скользящее среднее

SELECT 
    ticket_id, section_name, report_date, quantity,
    ROUND(AVG(quantity) OVER (
        PARTITION BY section_name 
        ORDER BY report_date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3
FROM it_tickets_clean
ORDER BY section_name, report_date;

-- Скользящая сумма за 3 периода:
SELECT 
    ticket_id, section_name, report_date, quantity,
    SUM(quantity) OVER (
        PARTITION BY section_name 
        ORDER BY report_date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_sum_3
FROM it_tickets_clean
ORDER BY section_name, report_date;