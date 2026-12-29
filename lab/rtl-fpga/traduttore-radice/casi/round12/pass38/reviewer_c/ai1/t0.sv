
module t0(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][11:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4, output logic [47:0] o5, output logic [47:0] o6);
  logic [3:0][11:0] x1;
  logic [3:0] ptr2;
  logic [3:0] gnt3;
  logic [3:0][11:0] x4;
  logic [3:0] ptr5;
  logic [3:0] gnt6;
  logic [3:0][11:0] x7;
  logic [3:0][11:0] x8;
  logic [47:0] m9 [6];
  logic [2:0] wa10;
  logic [2:0] ra11;
  logic [3:0][11:0] x12;
  logic [3:0][11:0] x13;
  logic [47:0] m14 [12];
  logic [3:0] wa15;
  logic [3:0] ra16;
  logic [3:0][11:0] x17;
  always_comb begin automatic logic d = 1'b0; gnt3 = '0; for (int j=0;j<8;j++) if (!d && be[j%4] && (j >= 4 || ptr2[j%4])) begin gnt3[j%4] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<4;i++) x1[3] |= ib[i] & {12{gnt3[i]}}; x1[1] ^= 12'(gnt3); end
  assign gnt6 = |(be & ptr5) ? (be & ptr5) & -(be & ptr5) : be & -be;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr5 <= '1; end else begin if (v & |gnt6) ptr5 <= ~((gnt6 - 1'b1) | gnt6); end
  always_comb begin x4 = '0; for (int i=0;i<4;i++) x4[0] |= x1[i] & {12{gnt6[i]}}; x4[1] ^= 12'(gnt6); end
  function automatic logic [3:0] lz7(input logic [11:0] x); logic [3:0] r; r = 4'd12; for (int i=0;i<12;i++) if (x[i]) r = 4'(11-i); return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx7 logic [3:0] n; assign n = lz7(x1[i]); always_comb begin x7[i] = x1[i] << n; x7[i][3:0] = x7[i][3:0] ^ n[3:0]; end end
  for (genvar i=0;i<4;i++) begin : gx8 assign x8[i] = c[2] ? 12'(($signed({1'b0,ib[i]}) - $signed({1'b0,x7[i]})) >>> 1) : ((c[0] & ~c[3]) ? (ib[i] & x7[i]) | (~ib[i] & x7[i]) : $signed(ib[i]) < 0 ? -ib[i] : ib[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa10 <= '0; ra11 <= '0; end else begin if (v) begin wa10 <= wa10 == 3'd5 ? '0 : wa10 + 1'b1; end if ((|c[3:1])) begin ra11 <= ra11 == 3'd5 ? '0 : ra11 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<4;i++) if (be[i]) m9[wa10][i*12+:12] <= ia[i];
  assign x12 = m9[ra11];
  for (genvar i=0;i<4;i++) always_comb begin x13[i] = x8[i] + x4[i]; if (c[1]) x13[i] = 12'((13'(x8[i]) + 13'(x4[i])) >> 1); else if ((c > 4'd9)) x13[i] = x13[i] ^ x4[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa15 <= '0; ra16 <= '0; end else begin if (v) begin wa15 <= wa15 == 4'd11 ? '0 : wa15 + 1'b1; end if (c[1]) begin ra16 <= ra16 == 4'd11 ? '0 : ra16 + 1'b1; end end
  always_ff @(posedge clk) if (v) m14[wa15] <= x12 ^ ia;
  always_ff @(posedge clk) x17 <= m14[ra16];
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x7;
  assign o3 = x8;
  assign o4 = x12;
  assign o5 = x13;
  assign o6 = x17;
endmodule
