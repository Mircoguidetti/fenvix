package p; localparam X=1; function automatic int f(); return X; endfunction endpackage package q; import p::*; localparam X=4; function automatic int g(); return f()+X; endfunction endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
import q::*; assign y=g(); assign r=5;

endmodule
