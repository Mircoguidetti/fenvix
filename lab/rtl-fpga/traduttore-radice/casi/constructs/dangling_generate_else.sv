module dangling_generate_else(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  generate if (1) if (0) begin assign x = a; end else begin assign x = b; end endgenerate wire x; always @(posedge clk) q <= x;
endmodule

