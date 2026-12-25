module v4_s(input clk, input [7:0] m, n, input [2:0] s, output logic [31:0] e); always_ff @(posedge clk) e <= (~{31'd0, m != n}) >> s; endmodule
module v4(output logic [31:0] a, input [2:0] s, input clk, input [7:0] f3, input [1:0] f2, input [7:0] x, output logic [14:0] d);
 logic [7:0] n, ub, acc;
 always_ff @(posedge clk) acc <= '1;
 always_comb begin d = 0; n = f3; d[4 + 4*x[0] +: 4] = acc; d[2:1] = n + ub; n = acc[5:3]; end
 assign ub = f2 <= n ? 0 : acc;
 v4_s u(.clk, .m(x), .n(f3), .s, .e(a));
endmodule
