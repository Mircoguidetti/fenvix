
module t32(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][3:0] ia, ib, output logic [11:0] o0, output logic [11:0] o1, output logic [11:0] o2, output logic [11:0] o3);
  logic [2:0][3:0] x1;
  logic [2:0] ptr2;
  logic [2:0] gnt3;
  logic [11:0] m4 [4];
  logic [1:0] wa5;
  logic [1:0] ra6;
  logic [2:0][3:0] x7;
  logic signed [10:0] s8;
  logic [2:0][3:0] x9;
  logic signed [10:0] t10 [0:4];
  logic signed [14:0] acc11;
  logic signed [14:0] r12;
  logic [2:0][3:0] x13;
  logic [2:0] ptr14;
  logic [2:0] gnt15;
  always_comb begin automatic logic d = 1'b0; gnt3 = '0; for (int j=0;j<6;j++) if (!d && be[j%3] && (j >= 3 || ptr2[j%3])) begin gnt3[j%3] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<3;i++) x1[0] |= ia[i] & {4{gnt3[i]}}; x1[1] ^= 4'(gnt3); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa5 <= '0; ra6 <= '0; end else begin if (v) begin wa5 <= wa5 + 1'b1; end if ((c[0] & ~c[3])) begin ra6 <= ra6 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<3;i++) if (be[i]) m4[wa5][i*4+:4] <= ib[i];
  always_ff @(posedge clk) x7 <= m4[ra6];
  for (genvar i=0;i<3;i++) assign t10[2+i] = $signed(ib[i]) * $signed(ib[i]);
  for (genvar i=0;i<2;i++) assign t10[i] = t10[2*i+1] + t10[2*i+2];
  assign s8 = t10[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc11 <= '0; end else begin if (v) begin acc11 <= c[1] ? 15'(s8) : acc11 + s8; end end
  assign r12 = (acc11 + 15'sd1) >>> 1;
  always_comb for (int i=0;i<3;i++) if (r12 > 15'sd7) x9[i] = 4'(15'sd7); else if (r12 < -15'sd8) x9[i] = {1'b1,{3{1'b0}}}; else x9[i] = 4'(r12) ^ ib[i];
  always_comb begin gnt15 = '0; for (int i=0;i<3;i++) if (be[i] && !(|gnt15)) gnt15[i] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr14 <= '1; end else begin if (v & |gnt15) ptr14 <= ~((gnt15 - 1'b1) | gnt15); end
  always_comb begin x13 = '0; for (int i=0;i<3;i++) x13[0] |= x7[i] & {4{gnt15[i]}}; x13[1] ^= 4'(gnt15); end
  assign o0 = x1;
  assign o1 = x7;
  assign o2 = x9;
  assign o3 = x13;
endmodule
