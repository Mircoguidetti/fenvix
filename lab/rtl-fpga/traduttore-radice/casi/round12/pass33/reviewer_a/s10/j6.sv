module s(input clk, output logic [7:0] k); logic [7:0] z = 8'd17; always_ff @(posedge clk) begin z <= z + 1; k <= z; end endmodule
module t(input clk, input [7:0] a, output logic [7:0] y, output [7:0] k); s u(clk, k); logic [7:0] r = u.z; always_ff @(posedge clk) begin r <= r + a; y <= r; end endmodule
