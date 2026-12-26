// all of y is written: no remark is needed
module f1(input clk, input [7:0] x, output reg [7:0] a);
 task k(input [7:0] x, output [7:0] y); begin y[3:0] = x[7:4]; y[7:4] = x[3:0]; end endtask
 always @(posedge clk) k(x, a); endmodule
// y[0] is not written when f is 0: a remark is needed
module f2(input clk, input f, input [7:0] x, output reg [7:0] a);
 task k(input f, input [7:0] x, output [7:0] y); if (f) y = x; else begin y[7:1] = x[6:0]; y[7] = ^x; end endtask
 always @(posedge clk) k(f, x, a); endmodule
// the same without the last one
module f3(input clk, input f, input [7:0] x, output reg [7:0] a);
 task k(input f, input [7:0] x, output [7:0] y); if (f) y = x; else begin y[7:1] = x[6:0]; end endtask
 always @(posedge clk) k(f, x, a); endmodule
module f4(input clk, input [2:0] op, input [7:0] x, output reg [7:0] a);
 task k(input [2:0] op, input [7:0] x, output [7:0] y); case (op) 0: y = x; 1: begin y[6:0] = x[7:1]; y[7] = x[0]; end default: begin y[7:1] = x[6:0]; y[7] = 1'b0; end endcase endtask
 always @(posedge clk) k(op, x, a); endmodule
