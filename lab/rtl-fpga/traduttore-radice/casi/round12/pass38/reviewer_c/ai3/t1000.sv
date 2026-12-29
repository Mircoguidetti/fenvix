
module t1000(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][23:0] ia, ib, output logic [287:0] o0, output logic [287:0] o1, output logic [287:0] o2);
  logic [11:0][23:0] x1;
  logic [11:0] ptr2;
  logic [11:0] gnt3;
  logic signed [52:0] s4;
  logic [11:0][23:0] x5;
  logic signed [52:0] t6 [0:22];
  logic signed [56:0] acc7;
  logic signed [56:0] r8;
  logic [11:0][23:0] x9;
  logic [11:0] ptr10;
  logic [11:0] gnt11;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<12;i++) x1[11] |= ib[i] & {24{gnt3[i]}}; x1[1] ^= 24'(gnt3); end
  for (genvar i=0;i<12;i++) assign t6[11+i] = $signed(ib[i]) * $signed(x1[i]);
  for (genvar i=0;i<11;i++) assign t6[i] = t6[2*i+1] + t6[2*i+2];
  assign s4 = t6[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc7 <= '0; end else begin if (v) begin acc7 <= c[1] ? 57'(s4) : acc7 + s4; end end
  assign r8 = (acc7 + 57'sd64) >>> 7;
  always_comb for (int i=0;i<12;i++) if (r8 > 57'sd8388607) x5[i] = 24'(57'sd8388607); else if (r8 < -57'sd8388608) x5[i] = {1'b1,{23{1'b0}}}; else x5[i] = 24'(r8) ^ ib[i];
  always_comb begin gnt11 = '0; for (int i=0;i<12;i++) if (be[i] && !(|gnt11)) gnt11[i] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr10 <= '1; end else begin if (v & |gnt11) ptr10 <= ~((gnt11 - 1'b1) | gnt11); end
  always_comb begin x9 = '0; for (int i=0;i<12;i++) x9[11] |= x1[i] & {24{gnt11[i]}}; x9[1] ^= 24'(gnt11); end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x9;
endmodule
