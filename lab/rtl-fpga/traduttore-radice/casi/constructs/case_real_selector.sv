module case_real_selector(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam S = 3; always @(posedge clk) case (S) 1: q <= d; 3: q <= e; default: q <= 0; endcase
endmodule

