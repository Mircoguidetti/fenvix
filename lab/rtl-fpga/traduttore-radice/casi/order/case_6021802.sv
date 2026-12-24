
module case_6021802(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p, output logic [5:0] o_v2 [0:3]);
  reg div1; always @(posedge clk2 or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg [5:0] v2 [0:3], v2_d [0:3]; always_comb begin v2_d = v2; if (d[2]) v2_d[d[1:0]] = v2_d[d[1:0]] + 1; if (en) v2_d[e[1:0]] = (div1 ? e : d); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v2 <= '{default: 0}; else v2 <= v2_d; assign o_v2 = v2;
  reg [5:0] q3;
  always @(posedge clk) q3 <= (q3 + e);
  reg [5:0] q4;
  always @(posedge clk) if (q3[4]) q4 <= (sel ? v2[0] : q3);
  reg [5:0] q5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= 6'd63; else if ((sel | ((en ^ (en & ((~en) & ((d[2] & div1) & en)))) & div1))) q5 <= q3;
  reg [1:0] r6_s; always @(posedge div1 or negedge rst_n) if (!rst_n) r6_s <= 0; else r6_s <= {r6_s[0], 1'b1}; wire r6 = r6_s[1];
  reg a7 = 0; reg [5:0] q8; always @(posedge div1) begin a7 = sel; q8 <= (e ^ d); end
  reg f9 = 0; always @(posedge a7 or negedge r6) if (!r6) f9 <= 1; else f9 <= a7;
  reg [5:0] q10 = 6'd5;
  always @(posedge clk) if (a7) q10 <= (q3 | d);
  assign o = {v2[0], q3, q4, q5, q8, q10}; assign p = {en, sel, div1, a7, f9};
endmodule
