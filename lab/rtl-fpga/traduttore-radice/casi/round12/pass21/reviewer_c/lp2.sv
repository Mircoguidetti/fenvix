module q13(input logic [15:0] s, output logic [3:0] a, v);
 task k(input f, input [3:0] x, output [3:0] y); if (f) begin y = x; end else begin for (int i = 1; i < 4; i++) y[i] = x[3 - i]; y[2 +: 2] = x[1:0]; end endtask
 always_comb begin k(1, s[3:0], a); k(0, s[7:4], v); end endmodule
module q14(input logic [15:0] s, output logic [3:0] a, v);
 task k(input f, input [3:0] x, output [3:0] y); if (f) begin y = x; end else begin for (int i = 1; i < 4; i++) y[i] = x[3 - i]; end endtask
 always_comb begin k(1, s[3:0], a); k(0, s[7:4], v); end endmodule
module q15(input clk, input logic [15:0] s, output logic [7:0] a);
 task k(input f, input [7:0] x, output [7:0] y); if (f) y = x; else begin for (int i = 1; i < 8; i++) y[i] = x[7 - i]; end endtask
 always @(posedge clk) k(s[8], s[7:0], a); endmodule
module q16(input clk, input logic [15:0] s, output logic [7:0] a);
 task k(input f, input [7:0] x, output [7:0] y); if (f) y = x; else begin for (int i = 0; i < 4; i++) y[i] = x[7 - i]; end endtask
 always @(posedge clk) k(s[8], s[7:0], a); endmodule
module q17(input clk, input logic [15:0] s, output logic [3:0] a);
 task k(input f, input [3:0] x, output [3:0] y); if (f) begin y = x; end else begin for (int i = 1; i < 4; i++) y[i] = x[3 - i]; y[2 +: 2] = x[1:0]; end endtask
 always @(posedge clk) k(s[8], s[3:0], a); endmodule
module q18(input clk, input logic [15:0] s, output logic [3:0] a);
 task k(input f, input [3:0] x, output [3:0] y); if (f) begin y = x; end else begin for (int i = 1; i < 4; i++) y[i] = x[3 - i]; end endtask
 always @(posedge clk) k(s[8], s[3:0], a); endmodule
module q19(input clk, input logic [15:0] s, output logic [3:0] a);
 task k(input f, input [3:0] x, output [3:0] y); if (f) begin y = x; end else begin y[3:1] = x[2:0]; y[2 +: 2] = x[1:0]; end endtask
 always @(posedge clk) k(s[8], s[3:0], a); endmodule
module q20(input clk, input logic [15:0] s, output logic [3:0] a);
 task k(input f, input [3:0] x, output [3:0] y); if (f) begin y = x; end else begin for (int i = 1; i < 3; i++) y[i] = x[3 - i]; y[3] = x[1]; end endtask
 always @(posedge clk) k(s[8], s[3:0], a); endmodule
