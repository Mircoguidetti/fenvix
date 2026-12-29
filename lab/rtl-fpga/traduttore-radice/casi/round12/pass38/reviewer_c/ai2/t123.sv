
module t123(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][3:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [15:0] o4);
  logic [3:0][3:0] x1;
  logic [3:0][3:0] x2;
  logic [3:0][3:0] x3;
  logic [3:0][3:0] x4;
  typedef enum logic [1:0] {st_5_I, st_5_R, st_5_D, st_5_X} st_5;
  st_5 q6;
  st_5 n7;
  logic [3:0] cnt8;
  logic [15:0] m9 [4];
  logic [1:0] wa10;
  logic [1:0] ra11;
  logic [3:0][3:0] x12;
  logic [3:0][3:0] x13;
  for (genvar i=0;i<4;i++) always_comb begin x1[i] = ia[i] - ib[i]; if ((|c[3:1])) x1[i] = (ia[i] > ib[i]) ? ia[i] : ib[i]; else if (c[2]) x1[i] = x1[i] ^ ib[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin x3 <= ib; end
  always_comb begin n7 = q6; x4 = '0; case (q6) st_5_I: if (v) n7 = st_5_R; st_5_R: begin x4 = ia; if (cnt8 == 4'd2) n7 = st_5_D; end st_5_D: begin x4[0] = 4'(cnt8); n7 = c[0] ? st_5_I : st_5_R; end default: n7 = st_5_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q6 <= st_5_I; cnt8 <= '0; end else begin q6 <= n7; if (q6 == st_5_R) cnt8 <= cnt8 + 1'b1; else cnt8 <= '0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa10 <= '0; ra11 <= '0; end else begin if (v) begin wa10 <= wa10 + 1'b1; end if (c[1]) begin ra11 <= ra11 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<4;i++) if (be[i]) m9[wa10][i*4+:4] <= x4[i];
  assign x12 = (v && wa10 == ra11) ? x3 : m9[ra11];
  assign x13 = {<<4{x4}};
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x12;
  assign o4 = x13;
endmodule
