//--- s0
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [4]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin if (m[0] == d + i || m[1] == d + i) c = c + 1; m[i % 4] <= d + i; end y <= c; end endmodule
//--- s1
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [4]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin if ((d + 8'(i)) inside {m}) c = c + 1; m[i % 4] <= d + i; end y <= c; end endmodule
//--- s2
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [4], w [4]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin w = m; c = c ^ w[i % 4]; m[i % 4] <= d + i; end y <= c; end endmodule
//--- s3
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin if ((d + 8'(i)) inside {m}) c = c + 1; m[0] <= d + i; end y <= c; m[1] <= d; end endmodule
//--- s4
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], w [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin w = m; c = c + w[0]; m[0] <= d + i; m[1] <= m[0]; end y <= c; end endmodule
//--- s5
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], w [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin w = m; c = c + w[0]; m[0] <= d + i; end y <= c; end assign m[1] = 0; endmodule
//--- s6
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], w [2]; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin w = m; c = c + w[0] + w[1]; m <= '{d + i, d ^ i}; end y <= c; end endmodule
