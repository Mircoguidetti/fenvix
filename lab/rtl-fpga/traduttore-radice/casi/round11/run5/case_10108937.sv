
module case_10108937(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [6:0] p);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  reg [5:0] l2; always_latch if (!rst_n) l2 = 6'd5; else if (!clk) l2 = d;
  wire b3 = a1;
  wire h4, h5;
  assign h5 = d[1] | h4;
  assign h4 = l2[4] & h5;
  reg a6 = 0; reg [5:0] q7; always @(posedge clk) begin a6 = h4; q7 <= (e[5] ? l2 : l2); end
  reg [5:0] l8; always_latch if (clk & ((~b3) ^ d[2])) l8 = e;
  reg [5:0] q9;
  always @(negedge a1) if (h4) q9 <= ((a1 | h4) ? l2 : l8);
  assign o = {l2, q7, l8, q9}; assign p = {en, sel, a1, b3, h4, h5, a6};
endmodule
