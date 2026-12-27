# THLIVE-LOCK — ชุดติดตั้งสำหรับโฮสติ้งใหม่

แพ็กเกจนี้เป็น static React/Vite frontend พร้อม PHP API (PDO/MySQL) สำหรับ Apache/DirectAdmin ไม่รวมรหัสผู้ดูแล, รหัสผ่านฐานข้อมูล หรือไฟล์ตั้งค่าจริง

## สิ่งที่ต้องมี

- PHP 8.1 ขึ้นไป พร้อม PDO และ PDO MySQL
- MySQL 5.7+ หรือ MariaDB 10.2+ แนะนำ InnoDB และ utf8mb4
- Apache ที่อนุญาต `.htaccess` และ `mod_rewrite`
- HTTPS ที่ใช้งานได้

## ติดตั้ง

1. สร้างฐานข้อมูลและผู้ใช้ฐานข้อมูลใหม่ใน DirectAdmin/cPanel และให้สิทธิ์ผู้ใช้กับฐานข้อมูลนั้น
2. ใน phpMyAdmin เลือกฐานข้อมูลที่สร้าง แล้ว Import ไฟล์ `thlive-lock/thlive-lock-mysql-schema.sql`
3. อัปโหลดเนื้อหาภายในโฟลเดอร์ `thlive-lock/` ไปยังโฟลเดอร์เว็บที่ต้องการ เช่น `public_html/thlive-lock/` (คงโครงสร้าง `api/` และไฟล์ `.htaccess`)
4. ในโฟลเดอร์ `api/` คัดลอก `config.example.php` เป็น `config.php` แล้วกรอก `db_host`, `db_name`, `db_user`, `db_password` และ `LOCK_ADMIN_CODE` ด้วยค่าของโฮสใหม่ อย่าใส่ `config.php` ใน ZIP หรือส่งให้ผู้อื่น
5. จำกัด permission ของ `api/config.php` ให้เจ้าของบัญชีอ่านได้เท่านั้น (ปกติ 600 หรือ 640 ตามการตั้งค่าโฮส) โดย `.htaccess` ใน `api/` ปฏิเสธการอ่านไฟล์นี้ผ่านเว็บ
6. เปิด `https://โดเมน/เส้นทางติดตั้ง/` และตรวจว่าหน้าล็อกอินแสดงขึ้น จากนั้นล็อกอินด้วย `LOCK_ADMIN_CODE` ที่ตั้งไว้

> ถ้าติดตั้งใน path ที่ไม่ใช่ `/thlive-lock/` ให้ตรวจ/แก้ `RewriteBase` ใน `.htaccess` ที่ root ของแอปให้ตรงกับ path นั้น เช่น `/lock/` ต้องใช้ `RewriteBase /lock/`.

## ย้ายข้อมูลเดิม

Schema อย่างเดียวสร้างเฉพาะโครงสร้างตาราง ไม่ได้คัดลอกข้อมูลรหัสคีย์, อุปกรณ์, ประวัติ หรือค่าตั้งค่าจากฐานข้อมูลเดิม หากต้องการย้ายข้อมูล ให้ export เฉพาะฐานข้อมูล `THLIVE-LOCK` จากโฮสเดิม แล้ว import ลงฐานข้อมูลใหม่หลังตรวจว่าไม่มีข้อมูลของเว็บไซต์อื่นปะปน ห้าม export/import หรือแก้ฐานข้อมูลเว็บไซต์หลักโดยไม่ตั้งใจ

ถ้าต้องการคง admin code และ settings เดิม ให้ย้ายข้อมูลตาราง `app_settings` ที่เกี่ยวข้องอย่างปลอดภัยด้วย (ค่ารหัสแอดมินถูกเก็บเป็น hash) แล้วตั้ง `LOCK_ADMIN_CODE` ใน config ใหม่เป็น fallback ที่ปลอดภัย ไม่ใช้รหัสผ่านฐานข้อมูลเป็น admin code

## ตรวจสอบหลังติดตั้ง

- `GET /api/config.php` ควรได้ 403/ถูกปฏิเสธ ไม่ควรแสดงเนื้อหา config
- หน้าเว็บต้องโหลด asset ได้โดยไม่มี 404
- API ใช้ `POST /api/admin` และ `/api/public/lock/verify`, `/api/public/lock/heartbeat`
- ถ้าพบ HTTP 500 ให้ตรวจ PHP error log บนโฮสโดยไม่เปิดเผย log ต่อสาธารณะ และตรวจ PDO MySQL/ข้อมูล config

## ไฟล์ในแพ็กเกจ

- `thlive-lock/` — ไฟล์เว็บที่พร้อมอัปโหลด รวม PHP API และ config template
- `thlive-lock/thlive-lock-mysql-schema.sql` — schema สำหรับ import ผ่าน phpMyAdmin
- `thlive-lock/api/README.md` — รายละเอียด route และ API

สำรองฐานข้อมูลก่อนการย้ายหรือเปลี่ยนแปลงทุกครั้ง
