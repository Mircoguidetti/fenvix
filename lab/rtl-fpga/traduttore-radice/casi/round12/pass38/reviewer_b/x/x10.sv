
module x10(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] x; always_comb begin x = a; x += b; x <<= 1; x ^= v[i]; x[3:0] -= 4'd3; end assign q = x; assign r = {4{x}};
endmodule
