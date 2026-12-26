package q8; localparam X=5; function automatic int f(int a); return a+X; endfunction endpackage
module tm8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam X=9; import q8::f; assign y=f(X); assign e=14; endmodule 
