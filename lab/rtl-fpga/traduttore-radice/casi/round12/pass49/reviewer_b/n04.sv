//C clk=2 rst
module n04(input clk, rst, input h, input [2:0] w, output logic [6:0] p);
 function automatic logic [6:0] up(input logic [6:0] o, input logic [2:0] w); int n; up = o; n = 0; for (int l = 2; l >= 0; l--) begin up[n] = ~w[l]; n = 2 * n + 1 + w[l]; end endfunction
 always_ff @(posedge clk) if (rst) p <= '0; else if (h) p <= up(p, w); endmodule
