// time with latches: a register file of latches with gated clocks, N words of 32 bits, 2 read ports
module cg(input c, e, output g); logic l; always_latch if (!c) l = e; assign g = c & l; endmodule
module t(input clk, we, input [$clog2(@N)-1:0] wa, ra, rb, input [31:0] d, output [31:0] qa, qb); localparam N = @N; logic [31:0] m [N], dl; wire [N-1:0] g; always_latch if (!clk) dl = d;
 for (genvar i = 0; i < N; i++) begin : w cg u(clk, we && wa == i, g[i]); always_latch if (g[i]) m[i] = dl; end assign qa = m[ra], qb = m[rb]; endmodule
