//C clk=2
module sl #(parameter N=4)(input logic [7:0] x [N], input logic s, output logic [7:0] y [N-1:0]); always_comb begin y = x; if (s) y[N-1:1] = x[0:N-2]; end endmodule
module ar1(input clk, input logic [7:0] a, b, input s, e, output logic [7:0] y [4], output logic eq, output logic [31:0] f); logic [7:0] m [4], n [4], t [3:0]; assign n = '{a, b, a ^ b, 8'h3c}; sl u(m, s, t); always_ff @(posedge clk) begin if (e) m <= n; else m[0:2] <= m[1:3]; end assign y = s ? m : n; assign eq = m == n; assign f = {t[0], t[1], t[2], t[3]}; endmodule
