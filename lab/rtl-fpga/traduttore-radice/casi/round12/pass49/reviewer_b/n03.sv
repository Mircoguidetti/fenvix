//C clk=2 rst
module n03(input clk, rst, input h, input [2:0] w, output logic [2:0] v, output logic [6:0] p);
 // the same tree with the index of 3 bits, and written as (n << 1) + (w ? 2 : 1)
 always_ff @(posedge clk) if (rst) p <= '0; else if (h) begin automatic int n = 0; for (int l = 2; l >= 0; l--) begin p[n] <= ~w[l]; n = (n << 1) + (w[l] ? 2 : 1); end end
 always_comb begin int n; n = 0; for (int l = 2; l >= 0; l--) begin v[l] = p[n]; n = w[l] ? 2 * n + 2 : 2 * n + 1; end end endmodule
