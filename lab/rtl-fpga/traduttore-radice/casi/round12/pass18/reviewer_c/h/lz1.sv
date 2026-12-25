module t(input clk, input [7:0] a, output logic [15:0] o); always_comb begin automatic logic [15:0] d = 0; o = 16'd1000 / d + 16'd3; end endmodule
