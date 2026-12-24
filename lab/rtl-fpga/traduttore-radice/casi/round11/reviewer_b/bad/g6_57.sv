//C clk=2
module g6_57(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [18:0] o);
 reg g1l; always @* if (!clk) g1l = en; wire g1 = clk & g1l;
 reg rx2; always @(posedge clk or negedge rst_n) if (!rst_n) rx2 <= 0; else rx2 <= 1;
 reg [8:0] m3 [0:1];
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 2; k++) m3[k] <= k;  end else begin if (sel) m3[b[1]] <= {a, e[8:3]}; if (en) m3[a[0]] <= (d & {a, e[8:3]}); end
 always @(negedge clk) if (a[2]) m3[a[0]] <= (d ^ d);
 reg [8:0] r6; always @(posedge g1) r6 <= m3[en];
 wire [8:0] r7 = m3[en];
 assign o = {rx2, r6, r7};
endmodule
