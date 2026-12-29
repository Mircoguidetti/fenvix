
module t1011(input logic clk, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][16:0] ia, ib, output logic [101:0] o0, output logic [101:0] o1, output logic [101:0] o2, output logic [101:0] o3, output logic [101:0] o4, output logic [101:0] o5);
  logic [5:0][16:0] x1;
  logic [5:0][16:0] x2;
  logic [5:0] ptr3;
  logic [5:0] gnt4;
  logic [5:0][16:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [5:0][16:0] x10;
  logic [5:0][16:0] x11;
  logic [5:0][16:0] x12;
  logic [5:0][16:0] x13;
  always_comb for (int i=0;i<6;i++) x1[i] = ib[(i + ia[0][2:0]) % 6];
  always_comb begin gnt4 = '0; for (int i=0;i<6;i++) if (be[i] && !(|gnt4)) gnt4[i] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr3 <= '1; end else begin if (v & |gnt4) ptr3 <= ~((gnt4 - 1'b1) | gnt4); end
  always_comb begin x2 = '0; for (int i=0;i<6;i++) x2[5] |= x1[i] & {17{gnt4[i]}}; x2[1] ^= 17'(gnt4); end
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = ib; if (cnt9 == 4'd6) n8 = st_6_D; end st_6_D: begin x5[0] = 17'(cnt9); n8 = c[1] ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q7 <= st_6_I; cnt9 <= '0; end else begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  for (genvar i=0;i<6;i++) begin : gx10 assign x10[i] = c[2] ? 17'(x2[i] >>> x1[i][4:0]) : ((|c[3:1]) ? x2[i] < 0 ? -x2[i] : x2[i] : x2[i] + x1[i]); end
  function automatic logic [4:0] lz11(input logic [16:0] x); logic [4:0] r; r = '0; for (int i=16;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<6;i++) begin : gx11 logic [4:0] n; assign n = lz11(x10[i]); always_comb begin x11[i] = x10[i] << n; x11[i][4:0] = x11[i][4:0] ^ n[4:0]; end end
  for (genvar i=0;i<6;i++) begin : gx13 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x13[i] <= 17'(i); end else begin if (be[i]) begin x13[i] <= ib[i] + 17'(i); end end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x5;
  assign o3 = x10;
  assign o4 = x11;
  assign o5 = x13;
endmodule
