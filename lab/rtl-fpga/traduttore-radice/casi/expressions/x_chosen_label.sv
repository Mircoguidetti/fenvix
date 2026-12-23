module x_chosen_label(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam P = 1'b0; always @(posedge clk) case (e[4:0]) (P ? 6'd3 : (1'b1 / '0)): q <= d; 3'sh4: q <= 5; default: q <= 6'h25; endcase
endmodule
