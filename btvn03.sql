USE Session11_DB;
-- BẢNG TRANSACTION
CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT,
    amount DECIMAL(15, 2),
    log_message VARCHAR(255),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES accounts(accountID)
);

-- Viết Stored Procedure deposit_with_logging
DELIMITER //
CREATE PROCEDURE deposit_with_logging (p_account_id INT, p_amount DECIMAL (15,0))
BEGIN 
-- “Nếu trong procedure xảy ra bất kỳ lỗi SQL nào → thoát khỏi procedure và chạy khối xử lý lỗi”
       DECLARE EXIT HANDLER FOR SQLEXCEPTION
       BEGIN
          ROLLBACK;
          SELECT 'Đã xảy ra lỗi hệ thống! Giao dịc bị hủy.' AS STATUS;
          END;
          
	   --  Bắt đầu giao dịch 
       START TRANSACTION ;
       
       -- Bước 1: Cập nhật cộng thêm tiền vào bảng accounts.
      UPDATE accounts 
      SET balance = balance + p_amount
      WHERE accountID = p_account_id;
      
      -- Ghi lại lịch sử giao dịch 
      INSERT INTO transactions(account_id,amount,log_message)
      VALUES (p_account_id,p_amount,'Nạp tiền vào tài khoản');
      -- Nếu chạy đến đây mà không lỗi gì thì Commit
      COMMIT;
	SELECT 'Nạp tiền và ghi log thành công!' AS status;
END // 
DELIMITER ;


-- Kiểm tra trước khi nạp
SELECT * FROM accounts WHERE accountID = 3;
SELECT * FROM transactions;

-- Kiểm tra sau khi nạp thêm 1.000.000 VNĐ cho tài khoản ID = 3.
CALL deposit_with_logging (3,1000000);
SELECT * FROM transactions

       