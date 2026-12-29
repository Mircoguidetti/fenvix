module m136_4 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m136_15 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t136(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3, output logic [63:0] o4, output logic [63:0] o5);
  logic [3:0][15:0] x1;
  logic gck2;
  logic lat3;
  logic [3:0][15:0] x4;
  logic [3:0][15:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [63:0] m10 [4];
  logic [1:0] wa11;
  logic [1:0] ra12;
  logic [3:0][15:0] x13;
  logic [3:0][15:0] x14;
  logic [3:0][15:0] x15;
  always_latch if (!clk) lat3 = v & c[1] | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2) begin x1 <= ib; end
  m136_4 #(.W(16), .D(3)) ux4 [3:0] (.clk(clk), .en(be), .d(ia), .k(ia), .q(x4));
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = x4; if (cnt9 == 4'd5) n8 = st_6_D; end st_6_D: begin x5[0] = 16'(cnt9); n8 = (|c[3:1]) ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk) begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  assign wa11 = 2'(c); assign ra12 = 2'(be ^ {4{v}});
  always_ff @(posedge clk) if (v) m10[wa11] <= x4 ^ x5;
  always_ff @(posedge clk2) x13 <= m10[ra12];
  for (genvar i=0;i<4;i++) always_comb begin x14[i] = 16'((17'(x4[i]) + 17'(x13[i])) >> 1); if ((c[0] & ~c[3])) x14[i] = 16'(x4[i] * x13[i]); else if (c[0]) x14[i] = x14[i] ^ x13[i]; end
  for (genvar i=0;i<4;i++) begin : gx15 m136_15 #(.D(3), .T(logic [15:0])) u (.clk, .en(v), .d(ib[i]), .k(x14[3-i]), .q(x15[i])); end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x13;
  assign o4 = x14;
  assign o5 = x15;
endmodule
