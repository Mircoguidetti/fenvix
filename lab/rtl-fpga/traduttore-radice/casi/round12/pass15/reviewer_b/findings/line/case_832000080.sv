
module case_832000080(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p, output logic [5:0] o_v2 [0:3]);
  reg f1 = 0;
`line 7 "x.v" 0
 always @(posedge clk) f1 <= sel;
  reg [5:0] v2 [0:3], v2_d [0:3];
`line 7 "x.v" 0
 always_comb begin v2_d = v2; if (en) v2_d[d[1:0]] = v2_d[d[1:0]] + 1; if (d[4]) v2_d[d[1:0]] = (e & e); end
`line 7 "x.v" 0
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) v2 <= '{default: 0}; else v2 <= v2_d;
`line 7 "x.v" 0
 assign o_v2 = v2;
  reg [5:0] t3;
`line 7 "x.v" 0
 always @(posedge clk) t3 = (e ^ 6'd63);
  reg [5:0] q4;
`line 7 "x.v" 0
 always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'd5; else if (v2[0][2]) q4 <= t3;
  reg f5 = 1;
`line 7 "x.v" 0
 always @(negedge clk or negedge rst_n) if (!rst_n) f5 <= 1; else f5 <= f1;
  reg [5:0] m6;
`line 7 "x.v" 0
 always @(posedge clk) if (f1) m6 = (q4 - e);
`line 7 "x.v" 0
 always @(posedge clk) if (f1) m6 = t3;
  reg [5:0] t7;
`line 7 "x.v" 0
 always @(posedge clk) t7 = (t7 | v2[0]);
  reg f8 = 1;
`line 7 "x.v" 0
 always @(posedge clk or negedge rst_n) if (!rst_n) f8 <= 1; else f8 <= ((~sel) & en);
  reg [5:0] q9;
`line 7 "x.v" 0
 always @(posedge f5 or negedge rst_n) if (!rst_n) q9 <= 6'd0; else if (!rst_n) q9 <= 6'd0; else q9 <= (d - 6'd5);
`line 7 "x.v" 0
 assign o = {v2[0], t3, q4, m6, t7, q9};
`line 7 "x.v" 0
 assign p = {en, sel, f1, f5, f8};
endmodule
