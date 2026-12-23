module unique_zero_case_overlap(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique0 case (c) 4'd1, 4'd2: q <= d; 4'd2, 4'd3: q <= c; endcase
endmodule
