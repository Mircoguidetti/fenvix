//C clk=2 rst
module n02(input clk, rst, input h, input [2:0] w, output logic [2:0] v, output logic [6:0] p);
 always_ff @(posedge clk) if (rst) p <= '0; else if (h) begin automatic int n = 0; for (int l = 2; l >= 0; l--) begin p[n] <= ~w[l]; n = 2 * n + 1 + w[l]; end end
 always_comb begin automatic logic [2:0] n = 0; for (int l = 2; l >= 0; l--) begin v[l] = p[n]; n = {n[1:0], 1'b1} + p[n]; end end endmodule
