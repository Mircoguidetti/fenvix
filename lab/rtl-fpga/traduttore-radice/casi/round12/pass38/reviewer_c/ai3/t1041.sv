
module t1041(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][32:0] ia, ib, output logic [98:0] o0, output logic [98:0] o1, output logic [98:0] o2, output logic [98:0] o3);
  logic [2:0][32:0] x1;
  logic [2:0][32:0] x2;
  typedef enum logic [1:0] {st_3_I, st_3_R, st_3_D, st_3_X} st_3;
  st_3 q4;
  st_3 n5;
  logic [3:0] cnt6;
  logic [2:0][32:0] x7;
  logic signed [68:0] s8;
  logic [2:0][32:0] x9;
  logic signed [72:0] acc10;
  logic signed [72:0] r11;
  for (genvar i=0;i<3;i++) always_comb begin x1[i] = ib[i] >> ia[i][5:0]; if (c[0]) x1[i] = (ib[i] & ia[i]) | (~ib[i] & ia[i]); else if ((c[0] & ~c[3])) x1[i] = x1[i] ^ ia[i]; end
  always_comb begin n5 = q4; x2 = '0; case (q4) st_3_I: if (v) n5 = st_3_R; st_3_R: begin x2 = x1; if (cnt6 == 4'd9) n5 = st_3_D; end st_3_D: begin x2[0] = 33'(cnt6); n5 = c[0] ? st_3_I : st_3_R; end default: n5 = st_3_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q4 <= st_3_I; cnt6 <= '0; end else begin q4 <= n5; if (q4 == st_3_R) cnt6 <= cnt6 + 1'b1; else cnt6 <= '0; end
  assign x7 = 99'({ib,x2} >> (x2[0][1:0] * 33));
  always_comb begin s8 = '0; for (int i=0;i<3;i++) s8 = s8 + $signed(ia[i]) * $signed(x1[i]); end
  always_ff @(posedge clk) if (!rst_n) begin acc10 <= '0; end else begin if (v) begin acc10 <= (|c[3:1]) ? 73'(s8) : acc10 + s8; end end
  assign r11 = (acc10 + 73'sd16384) >>> 15;
  always_comb for (int i=0;i<3;i++) if (r11 > 73'sd4294967295) x9[i] = 33'(73'sd4294967295); else if (r11 < -73'sd4294967296) x9[i] = {1'b1,{32{1'b0}}}; else x9[i] = 33'(r11) ^ ia[i];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x7;
  assign o3 = x9;
endmodule
