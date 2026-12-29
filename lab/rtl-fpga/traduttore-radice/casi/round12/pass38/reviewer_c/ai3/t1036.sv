
module t1036(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][23:0] ia, ib, output logic [287:0] o0, output logic [287:0] o1, output logic [287:0] o2);
  logic [11:0][23:0] x1;
  logic [11:0][23:0] x2;
  logic [11:0][23:0] x3;
  logic [11:0][23:0] x4;
  typedef enum logic [1:0] {st_5_I, st_5_R, st_5_D, st_5_X} st_5;
  st_5 q6;
  st_5 n7;
  logic [3:0] cnt8;
  always_ff @(posedge clk) begin x2 <= ia; end
  for (genvar i=0;i<12;i++) always_comb begin x3[i] = x2[i] < 0 ? -x2[i] : x2[i]; if (c[1]) x3[i] = ^x2[i] ? x2[i] : ~x2[i]; else if ((c > 4'd9)) x3[i] = x3[i] ^ x2[i]; end
  always_comb begin n7 = q6; x4 = '0; case (q6) st_5_I: if (v) n7 = st_5_R; st_5_R: begin x4 = x2; if (cnt8 == 4'd1) n7 = st_5_D; end st_5_D: begin x4[0] = 24'(cnt8); n7 = c[0] ? st_5_I : st_5_R; end default: n7 = st_5_I; endcase end
  always_ff @(posedge clk) begin q6 <= n7; if (q6 == st_5_R) cnt8 <= cnt8 + 1'b1; else cnt8 <= '0; end
  assign o0 = x2;
  assign o1 = x3;
  assign o2 = x4;
endmodule
