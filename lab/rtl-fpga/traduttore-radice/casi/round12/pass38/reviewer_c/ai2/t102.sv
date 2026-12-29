
module t102(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][7:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3, output logic [63:0] o4, output logic [63:0] o5, output logic [63:0] o6);
  logic [7:0][7:0] x1;
  logic [7:0][7:0] x2;
  logic [7:0][7:0] x3;
  typedef enum logic [1:0] {st_4_I, st_4_R, st_4_D, st_4_X} st_4;
  st_4 q5;
  st_4 n6;
  logic [3:0] cnt7;
  logic [7:0][7:0] x8;
  typedef enum logic [1:0] {st_9_I, st_9_R, st_9_D, st_9_X} st_9;
  st_9 q10;
  st_9 n11;
  logic [3:0] cnt12;
  logic [7:0][7:0] x13;
  logic [7:0][7:0] x14;
  logic [7:0][7:0] x15;
  logic [7:0][7:0] x16;
  logic [7:0][7:0] x17;
  typedef enum logic [1:0] {st_18_I, st_18_R, st_18_D, st_18_X} st_18;
  st_18 q19;
  st_18 n20;
  logic [3:0] cnt21;
  always_ff @(posedge clk) begin if ((c[0] & ~c[3])) begin x2 <= ib; end end
  always_comb begin n6 = q5; x3 = '0; case (q5) st_4_I: if (v) n6 = st_4_R; st_4_R: begin x3 = ia; if (cnt7 == 4'd9) n6 = st_4_D; end st_4_D: begin x3[0] = 8'(cnt7); n6 = (|c[3:1]) ? st_4_I : st_4_R; end default: n6 = st_4_I; endcase end
  always_ff @(posedge clk) begin q5 <= n6; if (q5 == st_4_R) cnt7 <= cnt7 + 1'b1; else cnt7 <= '0; end
  always_comb begin n11 = q10; x8 = '0; case (q10) st_9_I: if (v) n11 = st_9_R; st_9_R: begin x8 = x2; if (cnt12 == 4'd9) n11 = st_9_D; end st_9_D: begin x8[0] = 8'(cnt12); n11 = c[1] ? st_9_I : st_9_R; end default: n11 = st_9_I; endcase end
  always_ff @(posedge clk) begin q10 <= n11; if (q10 == st_9_R) cnt12 <= cnt12 + 1'b1; else cnt12 <= '0; end
  always_ff @(posedge clk) begin x14 <= x8; end
  for (genvar i=0;i<8;i++) always_comb begin x15[i] = x14[i][7] ^ x8[i][0] ? {x14[i][6:0], x8[i][7]} : x8[i]; if ((c[0] & ~c[3])) x15[i] = 8'((9'(x14[i]) + 9'(x8[i])) >> 1); else if ((c > 4'd9)) x15[i] = x15[i] ^ x8[i]; end
  always_comb for (int i=0;i<8;i++) begin unique case (c[1:0]) 2'd0: x16[i] = ia[i] << x15[i][2:0]; 2'd1: x16[i] = ia[i] < 0 ? -ia[i] : ia[i]; 2'd2: x16[i] = ia[i][7] ^ x15[i][0] ? {ia[i][6:0], x15[i][7]} : x15[i]; default: x16[i] = 8'(16'(ia[i]) * 16'(x15[i]) >>> 7); endcase end
  always_comb begin n20 = q19; x17 = '0; case (q19) st_18_I: if (v) n20 = st_18_R; st_18_R: begin x17 = x3; if (cnt21 == 4'd7) n20 = st_18_D; end st_18_D: begin x17[0] = 8'(cnt21); n20 = c[1] ? st_18_I : st_18_R; end default: n20 = st_18_I; endcase end
  always_ff @(posedge clk) begin q19 <= n20; if (q19 == st_18_R) cnt21 <= cnt21 + 1'b1; else cnt21 <= '0; end
  assign o0 = x2;
  assign o1 = x3;
  assign o2 = x8;
  assign o3 = x14;
  assign o4 = x15;
  assign o5 = x16;
  assign o6 = x17;
endmodule
