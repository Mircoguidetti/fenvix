module unique_casez_overlap(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique casez (c) 4'b1???: q <= d; 4'b?1??: q <= c; 4'b??1?: q <= 7; endcase
endmodule
