//C clk=2
module g6_134(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [15:0] o);
 reg g1l; always @* if (!clk) g1l = ~sel; wire g1 = clk & g1l;
 reg [7:0] m2 [0:7];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m2[k] <= k * 3 + 1;  end else begin if (e[1]) m2[e[2:0]][3:0] <= e; if (~e[1]) m2[e[2:0]][7:4] <= d; end
 always @(posedge clk) begin if (a[2]) m2[d[2:0]][3:0] <= {a, e[7:3]}; if (d[0]) m2[d[2:0]][7:4] <= (d - {a, e[7:3]}); end
 always @(posedge clk) if (sel) m2[d[2:0]] <= (d & e);
 reg [7:0] r6; always @(negedge clk) r6 <= m2[a[2:0]];
 reg [7:0] q7;
 always @(negedge clk) q7[3:0] <= q7[3:0] + ({a, e[7:3]} + e);
 always @(posedge clk) q7[7:4] <= q7[7:4] + r6;
 assign o = {r6, q7};
endmodule
