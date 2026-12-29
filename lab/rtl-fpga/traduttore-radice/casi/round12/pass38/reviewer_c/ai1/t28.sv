
module t28(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][3:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [7:0][3:0] x1;
  logic gck2;
  logic lat3;
  logic [7:0][3:0] x4;
  logic [7:0][3:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [7:0][3:0] x10;
  always_latch if (!clk) lat3 = v & (c[0] & ~c[3]) | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2 or negedge rst_n) if (!rst_n) begin x1 <= '0; end else begin x1 <= ib; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x4 <= '0; end else begin x4 <= ib; end
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = x1; if (cnt9 == 4'd4) n8 = st_6_D; end st_6_D: begin x5[0] = 4'(cnt9); n8 = c[0] ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q7 <= st_6_I; cnt9 <= '0; end else begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  always_comb for (int i=0;i<8;i++) x10[i] = ia[(i + x4[0][2:0]) % 8];
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x10;
endmodule
