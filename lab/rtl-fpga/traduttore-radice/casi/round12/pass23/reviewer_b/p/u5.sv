module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam A=3; function automatic int f(int x); int t; t=x+A; begin typedef enum {A=9} q; t=t+A; end return t; endfunction assign y=f(a); assign r=a+12;

endmodule
