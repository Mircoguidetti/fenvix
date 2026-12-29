
module t1040(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][10:0] ia, ib, output logic [32:0] o0, output logic [32:0] o1, output logic [32:0] o2, output logic [32:0] o3, output logic [32:0] o4);
  logic [2:0][10:0] x1;
  logic gck2;
  logic lat3;
  logic [32:0] m4 [8];
  logic [2:0] wa5;
  logic [2:0] ra6;
  logic [2:0][10:0] x7;
  logic [2:0][10:0] x8;
  logic [32:0] m9 [16];
  logic [3:0] wa10;
  logic [3:0] ra11;
  logic [2:0][10:0] x12;
  logic [2:0][10:0] x13;
  typedef enum logic [1:0] {st_14_I, st_14_R, st_14_D, st_14_X} st_14;
  st_14 q15;
  st_14 n16;
  logic [3:0] cnt17;
  always_latch if (!clk) lat3 = v & (|c[3:1]) | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2) begin x1 <= ia; end
  assign wa5 = 3'(c); assign ra6 = 3'(be ^ {3{v}});
  always_ff @(posedge clk) if (v) m4[wa5] <= x1 ^ ib;
  always_ff @(posedge clk) x7 <= m4[ra6];
  always_ff @(posedge clk) begin if (v) begin for (int i=0;i<3;i++) if (be[i]) x8[i] <= x1[i]; end end
  assign wa10 = 4'(c); assign ra11 = 4'(be ^ {3{v}});
  always_ff @(posedge clk) if (v) m9[wa10] <= x7 ^ x7;
  always_ff @(posedge clk) x12 <= m9[ra11];
  always_comb begin n16 = q15; x13 = '0; case (q15) st_14_I: if (v) n16 = st_14_R; st_14_R: begin x13 = x7; if (cnt17 == 4'd5) n16 = st_14_D; end st_14_D: begin x13[0] = 11'(cnt17); n16 = (c > 4'd9) ? st_14_I : st_14_R; end default: n16 = st_14_I; endcase end
  always_ff @(posedge clk) begin q15 <= n16; if (q15 == st_14_R) cnt17 <= cnt17 + 1'b1; else cnt17 <= '0; end
  assign o0 = x1;
  assign o1 = x7;
  assign o2 = x8;
  assign o3 = x12;
  assign o4 = x13;
endmodule
