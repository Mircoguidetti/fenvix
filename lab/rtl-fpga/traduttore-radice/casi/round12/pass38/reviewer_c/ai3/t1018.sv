
module t1018(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][23:0] ia, ib, output logic [287:0] o0, output logic [287:0] o1, output logic [287:0] o2, output logic [287:0] o3);
  logic [11:0][23:0] x1;
  typedef enum logic [1:0] {st_2_I, st_2_R, st_2_D, st_2_X} st_2;
  st_2 q3;
  st_2 n4;
  logic [3:0] cnt5;
  logic [52:0] s6;
  logic [11:0][23:0] x7;
  logic [56:0] acc8;
  logic [56:0] r9;
  logic [11:0][23:0] x10;
  logic [11:0][23:0] x11;
  typedef enum logic [1:0] {st_12_I, st_12_R, st_12_D, st_12_X} st_12;
  st_12 q13;
  st_12 n14;
  logic [3:0] cnt15;
  always_comb begin n4 = q3; x1 = '0; case (q3) st_2_I: if (v) n4 = st_2_R; st_2_R: begin x1 = ia; if (cnt5 == 4'd4) n4 = st_2_D; end st_2_D: begin x1[0] = 24'(cnt5); n4 = (c > 4'd9) ? st_2_I : st_2_R; end default: n4 = st_2_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q3 <= st_2_I; cnt5 <= '0; end else begin q3 <= n4; if (q3 == st_2_R) cnt5 <= cnt5 + 1'b1; else cnt5 <= '0; end
  always_comb begin s6 = '0; for (int i=0;i<12;i++) s6 = s6 + ib[i] * x1[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc8 <= '0; end else begin if (v) begin acc8 <= c[0] ? 57'(s6) : acc8 + s6; end end
  assign r9 = (acc8 + 57'd8388608) >> 24;
  always_comb for (int i=0;i<12;i++) if (r9 > 57'd16777215) x7[i] = 24'(57'd16777215); else x7[i] = 24'(r9) ^ ib[i];
  function automatic logic [4:0] lz10(input logic [23:0] x); logic [4:0] r; r = 5'd24; for (int i=0;i<24;i++) if (x[i]) r = 5'(23-i); return r; endfunction
  for (genvar i=0;i<12;i++) begin : gx10 logic [4:0] n; assign n = lz10(x1[i]); always_comb begin x10[i] = x1[i] << n; x10[i][4:0] = x10[i][4:0] ^ n[4:0]; end end
  always_comb begin n14 = q13; x11 = '0; case (q13) st_12_I: if (v) n14 = st_12_R; st_12_R: begin x11 = x7; if (cnt15 == 4'd1) n14 = st_12_D; end st_12_D: begin x11[0] = 24'(cnt15); n14 = (|c[3:1]) ? st_12_I : st_12_R; end default: n14 = st_12_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q13 <= st_12_I; cnt15 <= '0; end else begin q13 <= n14; if (q13 == st_12_R) cnt15 <= cnt15 + 1'b1; else cnt15 <= '0; end
  assign o0 = x1;
  assign o1 = x7;
  assign o2 = x10;
  assign o3 = x11;
endmodule
