module lp1(input clk, input [3:0] x, input [3:0] v, output reg [3:0] o);
 task k(input [3:0] x, output [3:0] y); integer i; begin for (i = 1; i < 4; i = i + 1) y[i] = x[3 - i]; y[0] = x[0] & y[1]; end endtask
 always @(posedge clk) k(x, o);
endmodule
