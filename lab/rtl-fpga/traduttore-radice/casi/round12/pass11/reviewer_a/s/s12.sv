module s12(input clk, input signed [7:0] a, input [7:0] b, input signed [3:0] c, output logic signed [15:0] x, y, output logic [15:0] z, output logic f, g, h);
 always_comb begin x = a * c + b; y = a * $signed(b) - c; z = (a + b) >>> 1; f = a < b; g = a < c; h = (a - c) > 4'sd3; end
endmodule
