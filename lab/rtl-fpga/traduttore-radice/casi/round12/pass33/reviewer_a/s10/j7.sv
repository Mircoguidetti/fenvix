module s(input clk, output logic [7:0] k); logic [7:0] z[2] = '{8'd17, 8'd18}; always_ff @(posedge clk) begin z[0] <= z[1]; k <= z[0]; end endmodule
module t(input clk, input [7:0] a, output logic [7:0] y, output [7:0] k); s u(clk, k); logic [7:0] r = u.z[1] + u.z[0]; always_ff @(posedge clk) begin r <= r + a; y <= r; end endmodule
