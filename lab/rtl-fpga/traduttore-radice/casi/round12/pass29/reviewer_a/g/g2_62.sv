// if ($clog2($clog2((g + g))) == (Q[g] >= 4'd8 ? Q[g] : 4'd8)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g2_62(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h35; localparam int W = 2; localparam [7:0] Q = 8'h77;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam [3:0] K = (5'd12 >>> 1);
  if ($clog2($clog2((g + g))) == (Q[g] >= 4'd8 ? Q[g] : 4'd8)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
