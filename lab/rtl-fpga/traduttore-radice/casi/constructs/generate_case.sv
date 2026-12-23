module generate_case(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam K = 2; generate case (K) 1: assign x = a; 2, 3: assign x = b; default: assign x = 0; endcase endgenerate wire x; always @(posedge clk) q <= x;
endmodule

