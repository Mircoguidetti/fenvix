module real_case_item(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) case (d) 8'(int'(2.5)): q <= 1; default: q <= d; endcase
endmodule

