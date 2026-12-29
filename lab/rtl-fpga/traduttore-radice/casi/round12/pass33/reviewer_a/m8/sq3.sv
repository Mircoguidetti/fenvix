module t(input clk, input signed [15:0] re, im, output logic h); wire [31:0] m = re*re + im*im; always_ff @(posedge clk) h <= m < 32'd400; endmodule
