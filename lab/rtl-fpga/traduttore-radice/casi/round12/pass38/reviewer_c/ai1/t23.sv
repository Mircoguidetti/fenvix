
module t23(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][7:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [15:0] o4, output logic [15:0] o5);
  logic [1:0][7:0] x1;
  logic [1:0][7:0] x2;
  logic [1:0][7:0] x3;
  logic [1:0][7:0] x4;
  typedef enum logic [1:0] {st_5_I, st_5_R, st_5_D, st_5_X} st_5;
  st_5 q6;
  st_5 n7;
  logic [3:0] cnt8;
  logic [1:0][7:0] x9;
  logic [1:0][7:0] x10;
  typedef enum logic [1:0] {st_11_I, st_11_R, st_11_D, st_11_X} st_11;
  st_11 q12;
  st_11 n13;
  logic [3:0] cnt14;
  assign x1 = 16'({ia,ib} >> (ib[0][0:0] * 8));
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x2 <= '0; end else begin if (v) begin x2 <= ia; end end
  for (genvar i=0;i<2;i++) always_comb begin x3[i] = 8'($countones(ib[i])) + ib[i]; if (c[1]) x3[i] = 8'($signed(ib[i]) >>> ib[i][2:0]); else if (c[0]) x3[i] = x3[i] ^ ib[i]; end
  always_comb begin n7 = q6; x4 = '0; case (q6) st_5_I: if (v) n7 = st_5_R; st_5_R: begin x4 = x1; if (cnt8 == 4'd3) n7 = st_5_D; end st_5_D: begin x4[0] = 8'(cnt8); n7 = (|c[3:1]) ? st_5_I : st_5_R; end default: n7 = st_5_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q6 <= st_5_I; cnt8 <= '0; end else begin q6 <= n7; if (q6 == st_5_R) cnt8 <= cnt8 + 1'b1; else cnt8 <= '0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x9 <= '0; end else begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x9[i] <= x1[i]; end end
  always_comb begin n13 = q12; x10 = '0; case (q12) st_11_I: if (v) n13 = st_11_R; st_11_R: begin x10 = ib; if (cnt14 == 4'd6) n13 = st_11_D; end st_11_D: begin x10[0] = 8'(cnt14); n13 = (|c[3:1]) ? st_11_I : st_11_R; end default: n13 = st_11_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q12 <= st_11_I; cnt14 <= '0; end else begin q12 <= n13; if (q12 == st_11_R) cnt14 <= cnt14 + 1'b1; else cnt14 <= '0; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x9;
  assign o5 = x10;
endmodule
