//C clk=2
module g6n_153(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [15:0] o);
 reg g1l; always @* if (!clk) g1l = ~d[0]; wire g1 = clk & g1l;
 reg [3:0] q2;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 0; else q2 <= d;
 reg [3:0] m3 [0:4];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 5; k++) m3[k] <= k;  end else if (d[0]) m3[e[2:0]] <= (d ^ d);
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 5; k++) m3[k] <= k;  end else if (a[2]) m3[(a[2:0] % 5)] <= e;
 always @(posedge clk) if (sel) m3[3] <= e;
 wire [3:0] r7 = m3[e[2:0]];
 reg [3:0] m8 [0:2];
 always @(posedge clk) if (a[2]) m8[2] <= {a, e[3:3]};
 always @(posedge clk) begin if ((sel & e[1])) m8[b[1:0]][1:0] <= (q2 ^ e); if (~en) m8[b[1:0]][3:2] <= (q2 & {a, e[3:3]}); end
 reg [3:0] r11; always @(negedge clk) r11 <= m8[a[1:0]];
 reg [3:0] m12 [0:2];
 always @(posedge g1) begin if (~a[2]) m12[(e[1:0] % 3)][1:0] <= (e & d); if ((a[2] ^ a[2])) m12[(e[1:0] % 3)][3:2] <= {a, e[3:3]}; end
 wire [3:0] r14 = m12[2];
 assign o = {q2, r7, r11, r14};
endmodule
