interface i14; logic [7:0] d; endinterface interface j14; logic [3:0] d; endinterface
module tt14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); i14 u(); j14 v(); assign u.d=a; assign v.d=a; assign y={u.d,4'd0,v.d}; assign e={a[7:0],4'd0,a[3:0]}; endmodule 
