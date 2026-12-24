//C clk=2
module g6n_81(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [11:0] o);
 reg g1l; always @* if (!clk) g1l = d[0]; wire g1 = clk & g1l;
 reg [5:0] q2;
 always @(posedge clk) if (~e[1]) q2 <= (e - d);
 reg [5:0] m3 [0:1];
 always @(posedge g1) begin if (e[1]) m3[a[0]][2:0] <= e; if (d[0]) m3[a[0]][5:3] <= ({a, e[5:3]} + q2); end
 always @(posedge clk) if (~a[2]) m3[b[1]] <= d;
 always @(posedge g1 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m3[k] <= 0;  end else if (sel) m3[b[1]] <= e;
 reg [5:0] r7; always @(posedge clk) r7 <= m3[en];
 assign o = {q2, r7};
endmodule
