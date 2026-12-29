
module t1043(input logic clk, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][16:0] ia, ib, output logic [101:0] o0, output logic [101:0] o1, output logic [101:0] o2, output logic [101:0] o3);
  logic [5:0][16:0] x1;
  logic [5:0][16:0] x2;
  logic [5:0][16:0] x3;
  typedef enum logic [1:0] {st_4_I, st_4_R, st_4_D, st_4_X} st_4;
  st_4 q5;
  st_4 n6;
  logic [3:0] cnt7;
  logic signed [37:0] s8;
  logic [5:0][16:0] x9;
  logic signed [41:0] acc10;
  logic signed [41:0] r11;
  for (genvar i=0;i<6;i++) always_comb begin x1[i] = (ia[i] == ia[i]) ? '1 : ia[i] ^ ia[i]; if (c[0]) x1[i] = 17'(34'($signed(ia[i])) * 34'($signed(ia[i])) >>> 8); else if ((c[0] & ~c[3])) x1[i] = x1[i] ^ ia[i]; end
  always_comb for (int i=0;i<6;i++) x2[i] = x1[(i + x1[0][2:0]) % 6];
  always_comb begin n6 = q5; x3 = '0; case (q5) st_4_I: if (v) n6 = st_4_R; st_4_R: begin x3 = x2; if (cnt7 == 4'd5) n6 = st_4_D; end st_4_D: begin x3[0] = 17'(cnt7); n6 = (|c[3:1]) ? st_4_I : st_4_R; end default: n6 = st_4_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q5 <= st_4_I; cnt7 <= '0; end else begin q5 <= n6; if (q5 == st_4_R) cnt7 <= cnt7 + 1'b1; else cnt7 <= '0; end
  always_comb begin s8 = '0; for (int i=0;i<6;i++) s8 = s8 + $signed(x1[i]) * $signed(x1[i]); end
  always_ff @(posedge clk) if (!rst_n) begin acc10 <= '0; end else begin if (v) begin acc10 <= (c > 4'd9) ? 42'(s8) : acc10 + s8; end end
  assign r11 = (acc10 + 42'sd1) >>> 1;
  always_comb for (int i=0;i<6;i++) if (r11 > 42'sd65535) x9[i] = 17'(42'sd65535); else if (r11 < -42'sd65536) x9[i] = {1'b1,{16{1'b0}}}; else x9[i] = 17'(r11) ^ x1[i];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x9;
endmodule
