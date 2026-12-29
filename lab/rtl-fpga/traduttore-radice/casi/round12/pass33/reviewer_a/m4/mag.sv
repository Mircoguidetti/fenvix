module t(input clk, input signed [15:0] re, im, input [31:0] th, output logic hit); always_ff @(posedge clk) hit <= 32'(re*re) + 32'(im*im) > th; endmodule
