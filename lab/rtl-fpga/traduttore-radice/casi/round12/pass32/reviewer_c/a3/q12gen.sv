module t(input clk, input [7:0] a, output logic [15:0] o); for (genvar g = 0; g < 2; g++) begin : G wire [7:0] w = g ? a : 0; always @(w) o[8*g +: 8] = w + 8'd3 + g; end endmodule
