
module t139(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][3:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4);
  logic [7:0][3:0] x1;
  logic [7:0][3:0] x2;
  logic gck3;
  logic lat4;
  logic [7:0][3:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [7:0][3:0] x10;
  typedef enum logic [1:0] {st_11_I, st_11_R, st_11_D, st_11_X} st_11;
  st_11 q12;
  st_11 n13;
  logic [3:0] cnt14;
  logic [31:0] m15 [16];
  logic [3:0] wa16;
  logic [3:0] ra17;
  logic [7:0][3:0] x18;
  logic [7:0][3:0] x19;
  always_latch if (!clk) lat4 = v & c[2] | c[3];
  assign gck3 = clk & lat4;
  always_ff @(posedge gck3) begin x2 <= ia; end
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = ib; if (cnt9 == 4'd5) n8 = st_6_D; end st_6_D: begin x5[0] = 4'(cnt9); n8 = c[1] ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk) begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  always_comb begin n13 = q12; x10 = '0; case (q12) st_11_I: if (v) n13 = st_11_R; st_11_R: begin x10 = x5; if (cnt14 == 4'd8) n13 = st_11_D; end st_11_D: begin x10[0] = 4'(cnt14); n13 = c[1] ? st_11_I : st_11_R; end default: n13 = st_11_I; endcase end
  always_ff @(posedge clk) begin q12 <= n13; if (q12 == st_11_R) cnt14 <= cnt14 + 1'b1; else cnt14 <= '0; end
  assign wa16 = 4'(c); assign ra17 = 4'(be ^ {8{v}});
  always_ff @(posedge clk) if (v) for (int i=0;i<8;i++) if (be[i]) m15[wa16][i*4+:4] <= x2[i];
  always_ff @(posedge clk) x18 <= m15[ra17];
  for (genvar i=0;i<8;i++) begin : gx19 always_ff @(posedge clk) begin if (be[i]) begin x19[i] <= x18[i] + 4'(i); end end end
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x10;
  assign o3 = x18;
  assign o4 = x19;
endmodule
