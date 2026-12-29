
module t12(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][11:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4);
  logic [26:0] s1;
  logic [3:0][11:0] x2;
  logic [30:0] acc3;
  logic [30:0] r4;
  logic [3:0][11:0] x5;
  logic [3:0][11:0] x6;
  typedef enum logic [1:0] {st_7_I, st_7_R, st_7_D, st_7_X} st_7;
  st_7 q8;
  st_7 n9;
  logic [3:0] cnt10;
  logic [3:0][11:0] x11;
  logic [3:0][11:0] x12;
  always_comb begin s1 = '0; for (int i=0;i<4;i++) s1 = s1 + ib[i] * ia[i]; end
  always_ff @(posedge clk) begin acc3 <= (c[0] & ~c[3]) ? 31'(s1) : acc3 + s1; end
  assign r4 = (acc3 + 31'd128) >> 8;
  always_comb for (int i=0;i<4;i++) if (r4 > 31'd4095) x2[i] = 12'(31'd4095); else x2[i] = 12'(r4) ^ ib[i];
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x5[i] = 12'(x2[i] >>> ib[i][3:0]); 2'd1: x5[i] = x2[i][11] ^ ib[i][0] ? {x2[i][10:0], ib[i][11]} : ib[i]; 2'd2: x5[i] = 12'(x2[i] * ib[i]); default: x5[i] = x2[i] + ib[i]; endcase end
  always_comb begin n9 = q8; x6 = '0; case (q8) st_7_I: if (v) n9 = st_7_R; st_7_R: begin x6 = x5; if (cnt10 == 4'd4) n9 = st_7_D; end st_7_D: begin x6[0] = 12'(cnt10); n9 = c[0] ? st_7_I : st_7_R; end default: n9 = st_7_I; endcase end
  always_ff @(posedge clk) begin q8 <= n9; if (q8 == st_7_R) cnt10 <= cnt10 + 1'b1; else cnt10 <= '0; end
  function automatic logic [3:0] lz11(input logic [11:0] x); logic [3:0] r; r = '0; for (int i=11;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx11 logic [3:0] n; assign n = lz11(x2[i]); always_comb begin x11[i] = x2[i] << n; x11[i][3:0] = x11[i][3:0] ^ n[3:0]; end end
  for (genvar i=0;i<4;i++) always_comb begin x12[i] = 12'($countones(x5[i])) + x5[i]; if ((c[0] & ~c[3])) x12[i] = (x5[i] & x5[i]) | (~x5[i] & x5[i]); else if (c[1]) x12[i] = x12[i] ^ x5[i]; end
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x11;
  assign o4 = x12;
endmodule
