// error of a sample from the middle, squared, summed to an accumulator, then scaled with its sign
module top(input clk, rst, input signed [7:0] err, input [15:0] base, output logic signed [15:0] q);
  wire signed [15:0] sm = $signed(err ** 2 + base) >>> 2;
  always_ff @(posedge clk) if (rst) q <= 0; else q <= sm;
endmodule
