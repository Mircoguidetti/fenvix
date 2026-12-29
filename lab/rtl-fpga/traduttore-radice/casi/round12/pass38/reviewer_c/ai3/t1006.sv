
module t1006(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][16:0] ia, ib, output logic [33:0] o0, output logic [33:0] o1, output logic [33:0] o2, output logic [33:0] o3);
  logic [1:0][16:0] x1;
  typedef enum logic [1:0] {st_2_I, st_2_R, st_2_D, st_2_X} st_2;
  st_2 q3;
  st_2 n4;
  logic [3:0] cnt5;
  logic [1:0][16:0] x6;
  logic [1:0][16:0] x7;
  typedef enum logic [1:0] {st_8_I, st_8_R, st_8_D, st_8_X} st_8;
  st_8 q9;
  st_8 n10;
  logic [3:0] cnt11;
  logic [1:0][16:0] x12;
  always_comb begin n4 = q3; x1 = '0; case (q3) st_2_I: if (v) n4 = st_2_R; st_2_R: begin x1 = ia; if (cnt5 == 4'd1) n4 = st_2_D; end st_2_D: begin x1[0] = 17'(cnt5); n4 = c[1] ? st_2_I : st_2_R; end default: n4 = st_2_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q3 <= st_2_I; cnt5 <= '0; end else begin q3 <= n4; if (q3 == st_2_R) cnt5 <= cnt5 + 1'b1; else cnt5 <= '0; end
  function automatic logic [4:0] lz6(input logic [16:0] x); logic [4:0] r; r = '0; for (int i=16;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx6 logic [4:0] n; assign n = lz6(x1[i]); always_comb begin x6[i] = x1[i] << n; x6[i][4:0] = x6[i][4:0] ^ n[4:0]; end end
  always_comb begin n10 = q9; x7 = '0; case (q9) st_8_I: if (v) n10 = st_8_R; st_8_R: begin x7 = ib; if (cnt11 == 4'd7) n10 = st_8_D; end st_8_D: begin x7[0] = 17'(cnt11); n10 = c[0] ? st_8_I : st_8_R; end default: n10 = st_8_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q9 <= st_8_I; cnt11 <= '0; end else begin q9 <= n10; if (q9 == st_8_R) cnt11 <= cnt11 + 1'b1; else cnt11 <= '0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x12 <= '0; end else begin if (c[2]) begin x12 <= x1; end end
  assign o0 = x1;
  assign o1 = x6;
  assign o2 = x7;
  assign o3 = x12;
endmodule
