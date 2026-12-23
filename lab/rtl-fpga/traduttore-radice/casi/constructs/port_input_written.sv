module port_input_written(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] w; port_input_written_c u(.x(c), .y(w)); always @(posedge clk) q <= w;
endmodule
module port_input_written_c(input signed [5:0] x, output signed [3:0] y); assign y = x >>> 1; endmodule
