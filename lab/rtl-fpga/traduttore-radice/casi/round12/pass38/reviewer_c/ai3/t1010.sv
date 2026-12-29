
module t1010(input logic clk, rst_n, v, input logic [3:0] c, input logic [8:0] be, input logic [8:0][8:0] ia, ib, output logic [80:0] o0, output logic [80:0] o1, output logic [80:0] o2, output logic [80:0] o3, output logic [80:0] o4, output logic [80:0] o5);
  logic [22:0] s1;
  logic [8:0][8:0] x2;
  logic [22:0] t3 [0:16];
  logic [26:0] acc4;
  logic [26:0] r5;
  logic [8:0][8:0] x6;
  typedef enum logic [1:0] {st_7_I, st_7_R, st_7_D, st_7_X} st_7;
  st_7 q8;
  st_7 n9;
  logic [3:0] cnt10;
  logic [8:0][8:0] x11;
  logic [8:0] ptr12;
  logic [8:0] gnt13;
  logic [8:0][8:0] x14;
  logic [8:0][8:0] x15;
  logic [8:0][8:0] x16;
  logic [8:0][8:0] x17;
  for (genvar i=0;i<9;i++) assign t3[8+i] = ib[i] * ib[i];
  for (genvar i=0;i<8;i++) assign t3[i] = t3[2*i+1] + t3[2*i+2];
  assign s1 = t3[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc4 <= '0; end else begin if (v) begin acc4 <= c[0] ? 27'(s1) : acc4 + s1; end end
  assign r5 = (acc4 + 27'd8) >> 4;
  always_comb for (int i=0;i<9;i++) if (r5 > 27'd511) x2[i] = 9'(27'd511); else x2[i] = 9'(r5) ^ ib[i];
  always_comb begin n9 = q8; x6 = '0; case (q8) st_7_I: if (v) n9 = st_7_R; st_7_R: begin x6 = x2; if (cnt10 == 4'd3) n9 = st_7_D; end st_7_D: begin x6[0] = 9'(cnt10); n9 = (c[0] & ~c[3]) ? st_7_I : st_7_R; end default: n9 = st_7_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q8 <= st_7_I; cnt10 <= '0; end else begin q8 <= n9; if (q8 == st_7_R) cnt10 <= cnt10 + 1'b1; else cnt10 <= '0; end
  always_comb begin automatic logic d = 1'b0; gnt13 = '0; for (int j=0;j<18;j++) if (!d && be[j%9] && (j >= 9 || ptr12[j%9])) begin gnt13[j%9] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr12 <= '1; end else begin if (v & |gnt13) ptr12 <= ~((gnt13 - 1'b1) | gnt13); end
  always_comb begin x11 = '0; for (int i=0;i<9;i++) x11[8] |= ib[i] & {9{gnt13[i]}}; x11[1] ^= 9'(gnt13); end
  function automatic logic [3:0] lz14(input logic [8:0] x); logic [3:0] r; r = 4'd9; for (int i=0;i<9;i++) if (x[i]) r = 4'(8-i); return r; endfunction
  for (genvar i=0;i<9;i++) begin : gx14 logic [3:0] n; assign n = lz14(x6[i]); always_comb begin x14[i] = x6[i] << n; x14[i][3:0] = x14[i][3:0] ^ n[3:0]; end end
  function automatic logic [3:0] lz15(input logic [8:0] x); logic [3:0] r; r = '0; for (int i=8;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<9;i++) begin : gx15 logic [3:0] n; assign n = lz15(x14[i]); always_comb begin x15[i] = x14[i] << n; x15[i][3:0] = x15[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x17 <= '0; end else begin for (int i=0;i<9;i++) if (be[i]) x17[i] <= x15[i]; end
  assign o0 = x2;
  assign o1 = x6;
  assign o2 = x11;
  assign o3 = x14;
  assign o4 = x15;
  assign o5 = x17;
endmodule
