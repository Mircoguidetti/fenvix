//C clk=2
module g6n_179(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [8:0] d, input [8:0] e, output [54:0] o);
 reg g1l; always @* if (!clk) g1l = ~a[2]; wire g1 = clk & g1l;
 reg rx2; always @(posedge clk or negedge rst_n) if (!rst_n) rx2 <= 0; else rx2 <= 1;
 reg [8:0] m3 [0:4];
 always @(negedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 5; k++) m3[k] <= 0;  end else begin if ((d[0] & rx2)) m3[e[2:0]][3:0] <= (e & e); if (d[0]) m3[e[2:0]][8:4] <= d; end
 always @(posedge g1) m3[(a[2:0] % 5)] <= d;
 always @(posedge g1 or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 5; k++) m3[k] <= 0;  end else if (~sel) m3[e[2:0]] <= e;
 wire [8:0] r7 = m3[d[2:0]];
 reg [8:0] m8 [0:7];
 always @(posedge clk) begin if (~rx2) m8[b[2:0]][3:0] <= ({a, e[8:3]} ^ r7); if (~d[0]) m8[b[2:0]][8:4] <= e; end
 reg [8:0] r10; always @* if (!clk) r10 = m8[b[2:0]];
 reg [8:0] m11 [0:7];
 always @(posedge g1) if ((d[0] | sel)) m11[b[2:0]] <= (d ^ e);
 always @(posedge clk) if ((sel | sel)) m11[a[2:0]] <= {a, e[8:3]};
 always @(posedge clk) for (int i14 = 0; i14 < 8; i14++) if (e[i14 % 9]) m11[i14] <= {a, e[8:3]} + i14;
 wire [8:0] r15 = m11[e[2:0]];
 wire [8:0] r16 = m11[e[2:0]];
 reg [8:0] m17 [0:3];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m17[k] <= 0;  end else for (int i18 = 0; i18 < 4; i18++) if (e[i18]) m17[a[1:0]][2*i18 +: 2] <= r16 >> i18;
 always @(posedge g1) if ((rx2 ^ a[2])) m17[a[1:0]] <= r15;
 reg [8:0] r20; always @(posedge g1) r20 <= m17[d[1:0]];
 reg [8:0] r21; always @(posedge clk) r21 <= m17[b[1:0]];
 assign o = {rx2, r7, r10, r15, r16, r20, r21};
endmodule
