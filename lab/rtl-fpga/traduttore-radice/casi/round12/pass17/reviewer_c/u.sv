//--- u1
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin if (8'(i) inside {m}) c = c + 1; m <= '{d, ~d}; end y <= c; end endmodule
//--- u2
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], w [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin w[0] = m[0]; w[1] = m[1]; c = c + w[0] + w[1]; m <= '{d + i, d ^ i}; end y <= c; end endmodule
//--- u3
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [4], w [4]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin w = m; m <= '{d, w[0], w[1], w[2]}; end y <= m[3]; end endmodule
//--- u4
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [4]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin m[1:3] <= m[0:2]; m[0] <= d; end y <= m[3]; end endmodule
//--- u5
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], w [2]; always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin w <= m; m <= '{d + i, d ^ i}; end y <= w[0] ^ w[1]; end endmodule
