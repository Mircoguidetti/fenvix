module case_signed_mix(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg signed [2:0] s; always @(posedge clk) begin s <= d; case (s) -1: q <= 1; 3'd6: q <= 2; 3: q <= 3; default: q <= 0; endcase end
endmodule

