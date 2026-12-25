
module case_832000355(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [3:0] p);
  localparam q1_on = 0; reg [5:0] q1 = 6'h2a;
`line 7 "x.v" 0
 always @(posedge clk2) if (q1_on) q1 <= (sel ? e : d);
  reg [5:0] m2;
`line 7 "x.v" 0
 always @(posedge clk) if (en) m2 = (d - e);
`line 7 "x.v" 0
 always @(posedge clk) if (en) m2 = (e[2] ? e : d);
  reg [5:0] ram3 [0:7]; wire [2:0] ram3_a = e; wire [2:0] ram3_b = (d ^ 6'd63); wire [5:0] ram3_d = ((~sel) ? d : m2); wire [5:0] ram3_e = d; reg [5:0] rd4;
  integer ram3_ia;
`line 7 "x.v" 0
 always @(posedge clk) begin if (e[1]) for (ram3_ia = 0; ram3_ia < 3; ram3_ia = ram3_ia + 1) if (q1[ram3_ia]) ram3[ram3_a][ram3_ia * 2 +: 2] <= ram3_d[ram3_ia * 2 +: 2]; rd4 <= ram3[ram3_a]; end
  integer ram3_ib;
`line 7 "x.v" 0
 always @(posedge clk) begin if ((sel ^ m2[5])) for (ram3_ib = 0; ram3_ib < 3; ram3_ib = ram3_ib + 1) if (q1[ram3_ib]) ram3[ram3_b][ram3_ib * 2 +: 2] <= ram3_e[ram3_ib * 2 +: 2]; end
  reg f5 = 0;
`line 7 "x.v" 0
 always @(posedge clk or negedge rst_n) if (!rst_n) f5 <= 1; else f5 <= en;
  reg [5:0] t6;
`line 7 "x.v" 0
 always @(posedge clk) t6 = rd4;
  reg [5:0] q7;
`line 7 "x.v" 0
 always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd63; else q7 <= (q7 - e);
  localparam q8_on = 0; reg [5:0] q8 = 6'd5;
  reg [5:0] q8_m [0:3];
`line 7 "x.v" 0
 always @(posedge clk2) if (q8_on && (f5 & sel)) q8_m[q7[1:0]] <= (d - m2);
`line 7 "x.v" 0
 always @* q8 = q8_m[d[1:0]];
  wire s9 = clk | en;
  localparam [5:0] t10 [0:7] = '{6'd63, 6'h2a, 6'd0, 6'd0, 6'h2a, 6'd0, 6'd63, 6'd63};
  reg [5:0] q11;
`line 7 "x.v" 0
 always @(posedge clk2) q11 <= t10[((((q8 | 6'd5)) / 6) % 7) & 7];
  reg [5:0] q12 = 6'd0;
`line 7 "x.v" 0
 always @(posedge clk2) if (m2[2]) q12 <= q12; else q12 <= (en ? e : d);
`line 7 "x.v" 0
 assign o = {q1, m2, rd4, t6, q7, q8, q11, q12};
`line 7 "x.v" 0
 assign p = {en, sel, f5, s9};
endmodule
