
module t1042(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][8:0] ia, ib, output logic [26:0] o0, output logic [26:0] o1, output logic [26:0] o2, output logic [26:0] o3, output logic [26:0] o4);
  logic [2:0][8:0] x1;
  logic signed [20:0] s2;
  logic [2:0][8:0] x3;
  logic signed [20:0] t4 [0:4];
  logic signed [24:0] acc5;
  logic signed [24:0] r6;
  logic [2:0][8:0] x7;
  logic [2:0][8:0] x8;
  logic [2:0] ptr9;
  logic [2:0] gnt10;
  logic [2:0][8:0] x11;
  typedef enum logic [1:0] {st_12_I, st_12_R, st_12_D, st_12_X} st_12;
  st_12 q13;
  st_12 n14;
  logic [3:0] cnt15;
  always_ff @(posedge clk) if (!rst_n) begin x1 <= '0; end else begin if (v) begin for (int i=0;i<3;i++) if (be[i]) x1[i] <= ib[i]; end end
  for (genvar i=0;i<3;i++) assign t4[2+i] = $signed(ia[i]) * $signed(ia[i]);
  for (genvar i=0;i<2;i++) assign t4[i] = t4[2*i+1] + t4[2*i+2];
  assign s2 = t4[0];
  always_ff @(posedge clk) if (!rst_n) begin acc5 <= '0; end else begin if (v) begin acc5 <= (c > 4'd9) ? 25'(s2) : acc5 + s2; end end
  assign r6 = (acc5 + 25'sd8) >>> 4;
  always_comb for (int i=0;i<3;i++) if (r6 > 25'sd255) x3[i] = 9'(25'sd255); else if (r6 < -25'sd256) x3[i] = {1'b1,{8{1'b0}}}; else x3[i] = 9'(r6) ^ ia[i];
  for (genvar i=0;i<3;i++) begin : gx7 assign x7[i] = c[1] ? x3[i][8] ^ ib[i][0] ? {x3[i][7:0], ib[i][8]} : ib[i] : (c[1] ? $signed(x3[i]) < 0 ? -x3[i] : x3[i] : 9'($signed(x3[i]) * $signed(ib[i]))); end
  always_comb begin gnt10 = '0; for (int i=0;i<3;i++) if (be[i] && !(|gnt10)) gnt10[i] = 1'b1; end
  always_ff @(posedge clk) if (!rst_n) begin ptr9 <= '1; end else begin if (v & |gnt10) ptr9 <= ~((gnt10 - 1'b1) | gnt10); end
  always_comb begin x8 = '0; for (int i=0;i<3;i++) x8[2] |= x3[i] & {9{gnt10[i]}}; x8[1] ^= 9'(gnt10); end
  always_comb begin n14 = q13; x11 = '0; case (q13) st_12_I: if (v) n14 = st_12_R; st_12_R: begin x11 = x8; if (cnt15 == 4'd7) n14 = st_12_D; end st_12_D: begin x11[0] = 9'(cnt15); n14 = (|c[3:1]) ? st_12_I : st_12_R; end default: n14 = st_12_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q13 <= st_12_I; cnt15 <= '0; end else begin q13 <= n14; if (q13 == st_12_R) cnt15 <= cnt15 + 1'b1; else cnt15 <= '0; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x7;
  assign o3 = x8;
  assign o4 = x11;
endmodule
