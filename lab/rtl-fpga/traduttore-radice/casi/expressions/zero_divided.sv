// a >>> 9 is always 0: Verilator writes 0 for 0 / x, not 1 as for x / x
module zero_divided(input clk, input signed [1:0] a, input [2:0] b, input [15:0] c, output reg [3:0] q);
  wire [35:0] w = ((a >>> 9) / &b) | c;
  always @(posedge clk) q <= w;
endmodule
