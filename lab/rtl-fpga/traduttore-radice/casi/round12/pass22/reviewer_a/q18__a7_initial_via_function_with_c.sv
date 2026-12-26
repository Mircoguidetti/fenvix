// a7 initial via function with const arg
module t(input clk, input [7:0] a, output logic [15:0] g, h); function automatic logic [15:0] f(input logic [7:0] u, input logic signed [7:0] s); return u + s ** 2; endfunction initial begin g = f(1, -3); h = 64010; end always_ff @(posedge clk) if (a[0]) begin g <= a; h <= a; end endmodule
