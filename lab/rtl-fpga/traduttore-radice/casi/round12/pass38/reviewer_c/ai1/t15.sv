
module t15(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][7:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3);
  logic [1:0][7:0] x1;
  logic [1:0][7:0] x2;
  logic [1:0][7:0] x3;
  logic [15:0] m4 [16];
  logic [3:0] wa5;
  logic [3:0] ra6;
  logic [1:0][7:0] x7;
  logic [15:0][15:0] m8;
  logic [3:0] wa9;
  logic [3:0] ra10;
  logic [1:0][7:0] x11;
  always_ff @(posedge clk) begin x1 <= ia; end
  always_ff @(posedge clk) begin if ((c[0] & ~c[3])) begin x3 <= ib; end end
  assign wa5 = 4'(c); assign ra6 = 4'(be ^ {2{v}});
  always_ff @(posedge clk) if (v) m4[wa5] <= x3 ^ ia;
  always_ff @(posedge clk) x7 <= m4[ra6];
  assign wa9 = 4'(c); assign ra10 = 4'(be ^ {2{v}});
  always_ff @(posedge clk) if (v) m8[wa9] <= x1 ^ ia;
  always_ff @(posedge clk) x11 <= m8[ra10];
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x7;
  assign o3 = x11;
endmodule
