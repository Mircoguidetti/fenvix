module r1(input clk, input f, input [7:0] x, output reg [3:0] a);
 task k(input f, input [7:0] x, output [3:0] y); if (f) y = x; else y[2 +: 2] = x[1:0]; endtask
 always @(posedge clk) k(f, x, a); endmodule
module r2(input clk, input f, input [7:0] x, output reg [3:0] a);
 task k(input f, input [7:0] x, output [3:0] y); if (f) y = x; else begin y[3:2] = x[1:0]; y[1] = x[4]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
module r3(input clk, input f, input [7:0] x, output reg [7:0] a);
 task k(input f, input [7:0] x, output [7:0] y); if (f) y = x; else begin y[4 +: 4] = x[3:0]; y[3:1] = x[6:4]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
module r4(input clk, input f, input [7:0] x, output reg [7:0] a);
 task k(input f, input [7:0] x, output [7:0] y); if (f) y = x; else begin y[7:4] = x[3:0]; y[6:1] = x[6:1]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
