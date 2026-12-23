module case_width_mix(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) case (c) 8'd3: q <= 1; -1: q <= 2; 5'd17: q <= 3; 2'b10: q <= 4; default: q <= 0; endcase
endmodule

