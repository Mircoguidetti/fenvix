//C clk=2
module g6n_55(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [47:0] o);
 reg [7:0] m1 [0:7];
 always @(posedge clk) if (d[0]) m1[b[2:0]] <= (d & {a, e[7:3]});
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 8; k++) m1[k] <= k;  end else if ((a[2] ^ d[0])) m1[b[2:0]] <= {a, e[7:3]};
 wire [7:0] r4 = m1[b[2:0]];
 reg [7:0] r5; always @* if (!clk) r5 = m1[b[2:0]];
 reg [7:0] m6 [0:3];
 always @(posedge clk) if ((sel & a[2])) m6[b[1:0]] <= ({a, e[7:3]} + r5);
 always @(posedge clk) m6[e[1:0]] <= r5;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m6[k] <= k;  end else m6[a[1:0]] <= (r5 ^ e);
 reg [7:0] r10; always @(posedge clk) r10 <= m6[d[1:0]];
 reg [7:0] r11; always @(posedge clk) r11 <= m6[a[1:0]];
 reg [7:0] m12 [0:3];
 always @(posedge clk) begin if (~en) m12[a[1:0]][3:0] <= {a, e[7:3]}; if (e[1]) m12[a[1:0]][7:4] <= ({a, e[7:3]} + {a, e[7:3]}); end
 reg [7:0] r14; always @* if (!clk) r14 = m12[a[1:0]];
 reg [7:0] m15 [0:3];
 always @(negedge clk) for (int i16 = 0; i16 < 4; i16++) if (e[i16 % 8]) m15[i16] <= (r4 + r5) + i16;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < 4; k++) m15[k] <= k;  end else if (d[0]) m15[b[1:0]] <= (r4 + e);
 reg [7:0] r18; always @* if (!clk) r18 = m15[e[1:0]];
 assign o = {r4, r5, r10, r11, r14, r18};
endmodule
