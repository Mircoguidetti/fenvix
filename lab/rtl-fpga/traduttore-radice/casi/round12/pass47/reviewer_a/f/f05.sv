module cg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t(input clk, input [3:0] we, input te, input [31:0] d, input [1:0] ra, output logic [31:0] q, output logic [7:0] c);
// register file of latches, clock gates in a generate, bytes
logic [31:0] m [4]; wire [3:0] g; for (genvar i = 0; i < 4; i++) begin : r cg u(clk, we[i], te, g[i]); always_latch if (g[i]) m[i] = {d[31:8], d[7:0] ^ 8'(i)}; end
always_ff @(posedge clk) q <= m[ra]; always_ff @(posedge g[1]) c <= c + 1;
endmodule
