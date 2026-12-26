package pa13; typedef logic [7:0] b; endpackage package pb13; import pa13::*; export pa13::*; typedef b w; endpackage
module tx13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import pb13::*; w v; b z; assign v=a; assign z=v; assign y=z; assign e=a[7:0]; endmodule 
