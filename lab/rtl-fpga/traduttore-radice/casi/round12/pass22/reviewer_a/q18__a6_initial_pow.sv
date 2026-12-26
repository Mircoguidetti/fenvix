// a6 initial pow
module t(input clk, input [7:0] a, output logic [15:0] g, h); initial begin automatic logic signed [7:0] s = -3; automatic logic [7:0] u = 1; g = u + s ** 2; h = 64010; end always_ff @(posedge clk) if (a[0]) begin g <= a; h <= a; end endmodule
