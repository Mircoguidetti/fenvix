
module t38(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][11:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4);
  logic [3:0][11:0] x1;
  logic [2:0] sy2;
  logic tg3;
  logic [3:0][11:0] h4;
  logic [47:0] m5 [8];
  logic [2:0] wa6;
  logic [2:0] ra7;
  logic [3:0][11:0] x8;
  logic [3:0][11:0] x9;
  logic [3:0][11:0] x10;
  typedef enum logic [1:0] {st_11_I, st_11_R, st_11_D, st_11_X} st_11;
  st_11 q12;
  st_11 n13;
  logic [3:0] cnt14;
  logic [3:0][11:0] x15;
  always_ff @(posedge clk) if (v) begin tg3 <= ~tg3; h4 <= ib; end
  always_ff @(posedge clk2) begin sy2 <= {sy2[1:0], tg3}; if (sy2[2]^sy2[1]) x1 <= h4; end
  assign wa6 = 3'(c); assign ra7 = 3'(be ^ {4{v}});
  always_ff @(posedge clk) if (v) for (int i=0;i<4;i++) if (be[i]) m5[wa6][i*12+:12] <= ia[i];
  assign x8 = m5[ra7];
  for (genvar i=0;i<4;i++) begin : gx9 always_ff @(posedge clk) begin if (be[i]) begin x9[i] <= ia[i] + 12'(i); end end end
  always_comb begin n13 = q12; x10 = '0; case (q12) st_11_I: if (v) n13 = st_11_R; st_11_R: begin x10 = x8; if (cnt14 == 4'd4) n13 = st_11_D; end st_11_D: begin x10[0] = 12'(cnt14); n13 = (|c[3:1]) ? st_11_I : st_11_R; end default: n13 = st_11_I; endcase end
  always_ff @(posedge clk) begin q12 <= n13; if (q12 == st_11_R) cnt14 <= cnt14 + 1'b1; else cnt14 <= '0; end
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x15[i] = x10[i] + x9[i]; 2'd1: x15[i] = x10[i] << x9[i][3:0]; 2'd2: x15[i] = 12'($signed(x10[i]) >>> x9[i][3:0]); default: x15[i] = 12'(24'($signed(x10[i])) * 24'($signed(x9[i])) >>> 4); endcase end
  assign o0 = x1;
  assign o1 = x8;
  assign o2 = x9;
  assign o3 = x10;
  assign o4 = x15;
endmodule
