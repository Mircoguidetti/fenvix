
module t1021(input logic clk, rst_n, v, input logic [3:0] c, input logic [8:0] be, input logic [8:0][6:0] ia, ib, output logic [62:0] o0, output logic [62:0] o1, output logic [62:0] o2, output logic [62:0] o3, output logic [62:0] o4, output logic [62:0] o5, output logic [62:0] o6);
  logic [8:0][6:0] x1;
  logic [8:0][6:0] x2;
  logic [8:0] ptr3;
  logic [8:0] gnt4;
  logic [7:0][62:0] m5;
  logic [2:0] wa6;
  logic [2:0] ra7;
  logic [8:0][6:0] x8;
  logic [5:0][62:0] m9;
  logic [2:0] wa10;
  logic [2:0] ra11;
  logic [8:0][6:0] x12;
  logic [8:0][6:0] x13;
  logic [8:0][6:0] x14;
  logic [5:0][62:0] m15;
  logic [2:0] wa16;
  logic [2:0] ra17;
  logic [8:0][6:0] x18;
  assign x1 = {<<7{ib}};
  always_comb begin gnt4 = '0; for (int i=0;i<9;i++) if (be[i] && !(|gnt4)) gnt4[i] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr3 <= '1; end else begin if (v & |gnt4) ptr3 <= ~((gnt4 - 1'b1) | gnt4); end
  always_comb begin x2 = '0; for (int i=0;i<9;i++) x2[0] |= x1[i] & {7{gnt4[i]}}; x2[1] ^= 7'(gnt4); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa6 <= '0; ra7 <= '0; end else begin if (v) begin wa6 <= wa6 + 1'b1; end if ((c[0] & ~c[3])) begin ra7 <= ra7 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<9;i++) if (be[i]) m5[wa6][i*7+:7] <= x1[i];
  always_ff @(posedge clk) x8 <= m5[ra7];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa10 <= '0; ra11 <= '0; end else begin if (v) begin wa10 <= wa10 == 3'd5 ? '0 : wa10 + 1'b1; end if ((c[0] & ~c[3])) begin ra11 <= ra11 == 3'd5 ? '0 : ra11 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<9;i++) if (be[i]) m9[wa10][i*7+:7] <= x1[i];
  assign x12 = m9[ra11];
  function automatic logic [2:0] lz13(input logic [6:0] x); logic [2:0] r; r = 3'd7; for (int i=0;i<7;i++) if (x[i]) r = 3'(6-i); return r; endfunction
  for (genvar i=0;i<9;i++) begin : gx13 logic [2:0] n; assign n = lz13(x8[i]); always_comb begin x13[i] = x8[i] << n; x13[i][2:0] = x13[i][2:0] ^ n[2:0]; end end
  for (genvar i=0;i<9;i++) begin : gx14 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x14[i] <= 7'(i); end else begin if (be[i]) begin x14[i] <= ib[i] + 7'(i); end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa16 <= '0; ra17 <= '0; end else begin if (v) begin wa16 <= wa16 == 3'd5 ? '0 : wa16 + 1'b1; end if (c[0]) begin ra17 <= ra17 == 3'd5 ? '0 : ra17 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<9;i++) if (be[i]) m15[wa16][i*7+:7] <= ia[i];
  assign x18 = m15[ra17];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x8;
  assign o3 = x12;
  assign o4 = x13;
  assign o5 = x14;
  assign o6 = x18;
endmodule
