module s1(input clk, input f, input [7:0] x, output reg [3:0] a);
 task k(input f, input [7:0] x, output [3:0] y); if (f) y = x; else begin y[3:1] = x[2:0]; y[3:2] = x[1:0]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
module s2(input clk, input f, input [7:0] x, output reg [3:0] a);
 task k(input f, input [7:0] x, output [3:0] y); if (f) y = x; else begin y[3:1] = x[2:0]; y[2] = x[4]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
module s3(input clk, input f, input [7:0] x, output reg [3:0] a);
 task k(input f, input [7:0] x, output [3:0] y); if (f) y = x; else y[3:1] = x[2:0]; endtask
 always @(posedge clk) k(f, x, a); endmodule
module s4(input clk, input f, input [7:0] x, output reg [3:0] a);
 task k(input f, input [7:0] x, output [3:0] y); if (f) y = x; else begin y[2:1] = x[2:1]; y[2] = x[4]; y[3] = x[5]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
