//--- z1
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c [2]; always_comb begin c[0] = 0; c[1] = 0; if (e) c[0] = 1; if (d[0]) c[1] = 1; end always_ff @(posedge c[0]) y <= d; endmodule
//--- z2
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c [2]; always_comb begin c = '{0, 0}; if (e) c = '{1, d[0]}; end always_ff @(posedge c[0]) y <= d; endmodule
//--- z3
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c [2], z [2], o [2]; assign z = '{0, 0}; assign o = '{1, 1}; always_comb begin c = z; if (e) c = o; end always_ff @(posedge c[0]) y <= d; endmodule
//--- z4
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c; always_comb begin c = 0; if (e) c = 1; end always_ff @(posedge c) y <= d; endmodule
//--- z5
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], k [2]; initial m <= k; initial k = '{8'd3, 8'd4}; always_ff @(posedge clk) for (int i = 0; i < d[6:0]; i++) m[1] <= i; assign y = m[0] ^ m[1]; endmodule
//--- z6
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], k [2]; assign k = '{d, ~d}; always_ff @(posedge clk) begin y <= $past(m[0]) ^ m[1]; m <= k; end endmodule
//--- z7
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], k [2]; always_ff @(posedge clk) begin k <= '{d, ~d}; m = k; k[0] <= m[1]; y <= m[0]; end endmodule
//--- z8
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic [7:0] m [2] = '{1, 2}, k [2]; always_ff @(posedge clk) begin if (e) m <= k; m[0] <= d; end always_comb begin k = m; k[1] = m[0] + 1; end assign y = m[0] ^ m[1]; endmodule
//--- z9
module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2] = '{1, 2}, n [2] = '{9, 9}; always @* n = m; always_ff @(posedge clk) m <= n; assign y = m[0]; endmodule
