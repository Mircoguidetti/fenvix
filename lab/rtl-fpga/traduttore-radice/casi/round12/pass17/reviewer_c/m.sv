//--- m1
module t(input clk, input [3:0] d, output logic [3:0] y, z); function [3:0] f(input [3:0] a); reg [3:0] c; integer i; begin c = a + 1; for (i = 0; i < 4; i = i + 1) if (a[i]) c = c ^ i; f = c; end endfunction assign y = f(d); always @(posedge clk) z <= f(d ^ 1); endmodule
//--- m2
module t(input clk, input [3:0] d, output logic [3:0] y, z); task tk(input [3:0] a, output [3:0] b); reg [3:0] c; begin c = a + 1; b = c; end endtask always @* tk(d, y); always @(posedge clk) begin : p reg [3:0] v; tk(d, v); z <= v; end endmodule
//--- m3
module t(input clk, input [3:0] d, output logic [3:0] y, z); integer i; always @* begin y = 0; for (i = 0; i < 4; i = i + 1) y[i] = d[3-i]; end always @(posedge clk) for (i = 0; i < 4; i = i + 1) z[i] <= d[i] ^ y[i]; endmodule
//--- m4
module t(input clk, input [3:0] d, output logic [3:0] y, z); reg [3:0] tmp; always @(posedge clk) begin tmp = d + 1; y <= tmp; end always @(posedge clk) begin tmp = d ^ 3; z <= tmp; end endmodule
//--- m5
module t(input clk, rst, input [3:0] d, output logic [3:0] y, z); always @(posedge clk) begin y <= y + d; if (rst) y <= 0; end always @(posedge clk, posedge rst) begin if (rst) z <= 4'hA; else if (y == 3) z <= d; end endmodule
//--- m6
module t(input clk, input [3:0] d, output reg [3:0] y, output reg [3:0] z); reg [1:0] st; parameter S0 = 0, S1 = 1, S2 = 2; always @(posedge clk) case (st) S0: begin y <= d; st <= S1; end S1: begin if (d == 0) st <= S2; y <= y + 1; end S2: begin z <= y; st <= S0; end endcase endmodule
