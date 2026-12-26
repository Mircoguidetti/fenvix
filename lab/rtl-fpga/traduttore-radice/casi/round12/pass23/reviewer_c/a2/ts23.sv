package q23; localparam X=5; endpackage package r23; localparam X=9; endpackage interface i23; import q23::*; import r23::X; logic [7:0] v; assign v=X; endinterface
module ts23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); i23 u(); assign y=u.v; assign e=9; endmodule 
