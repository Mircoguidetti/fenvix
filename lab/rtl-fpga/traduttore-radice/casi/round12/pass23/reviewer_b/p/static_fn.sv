module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function int f(input int x); static int k=7; f=k+x; endfunction assign y=f(a); assign r=a+7;

endmodule
