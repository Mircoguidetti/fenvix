interface i17 #(parameter A=4); localparam T={A,A}; logic [63:0] v; assign v=T; endinterface
module tj17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); i17 u(); assign y=u.v; assign e=64'h400000004; endmodule 
