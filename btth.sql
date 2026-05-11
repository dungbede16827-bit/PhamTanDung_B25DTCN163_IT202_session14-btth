use RikkeiClinicDB;

DELIMITER //
create procedure ProcessEquipmentPurchase(in p_patient_id int ,in p_product_id int ,in p_quantity  int , out p_message varchar(100) )
begin 
 DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);	
 
 start TRANSACTION;
 -- lấy thông tin sản phẩm
 select price , stock into  v_price , v_stock
 from Products 
 where product_id = p_product_id;
 -- lấy thông tin ví 
 select balance ,status  into v_balance , v_status
 from Wallets
 where  patient_id  = p_patient_id ;
 
 if v_status = 'Inactive' then
 rollback;
 set p_message = 'Thất bại: Ví đang bị khóa';
 elseif p_quantity > v_stock then 
 rollback;
 set  p_message = 'Thất bại: Số lượng kho không đủ sản phẩm';
 else
 set v_total = p_quantity * v_price;
 if v_total > v_balance then 
 rollback;
 set p_message = 'Thất bại : số dư ví không đủ ';
 else 
 -- trừ tồn kho 
 update Products
 set stock = stock - p_quantity 
 where product_id = p_product_id ;
 -- trừ tiền trong ví
 update Wallets
 set balance = balance - v_total
 where patient_id = p_patient_id;
 
 commit;
 
 set p_message = 'Thành công : Đã sử lý đơn hàng';
 
 end if;
 end if;



 
 
 
 end //
 DELIMITER ;
 
 CALL ProcessEquipmentPurchase(101, 1, 2, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(101, 2, 10, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(102, 1, 1, @msg);
SELECT @msg;

CALL ProcessEquipmentPurchase(103, 1, 1, @msg);
SELECT @msg;