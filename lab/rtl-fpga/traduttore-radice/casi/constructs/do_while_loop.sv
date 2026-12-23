module do_while_loop(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] t; integer k; always @(posedge clk) begin t = d; k = 0; do begin t = t + k; k = k + 1; end while (k < 3); q <= t; end
endmodule

