//C clk=2
module f_stage_clk(input clk, input rst_n, input [3:0] i, output reg [3:0] q); logic s [0:4]; assign s[0] = i[0]; genvar g; for (g = 0; g < 4; g++) begin : k assign s[g+1] = s[g] ^ i[g]; end reg l; always_latch if (!clk) l = s[4]; wire ck = clk & l; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q <= 0; else q <= q + 1; endmodule
