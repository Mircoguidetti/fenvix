module x_chosen_signed(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam P = 1'b1; always @(posedge clk) case (e) (P ? 4'sbx010 : 4'sd3): q <= e; -8'sd6: q <= 8; 8'd2: q <= 9; default: q <= 6'h25; endcase
endmodule
