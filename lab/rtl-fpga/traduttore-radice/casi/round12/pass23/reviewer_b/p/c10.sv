package p; function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; default: return 1; endcase endfunction function automatic int g(int x); return f(x)+1; endfunction endpackage
module m #(parameter K=1)(output [31:0] o); assign o=K; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
m #(.K(p::g(9))) u(y[31:0]); assign y[63:32]=0; assign r=4;

endmodule
