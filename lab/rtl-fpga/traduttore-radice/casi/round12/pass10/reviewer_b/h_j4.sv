module dv(input [7:0] n, d, output [7:0] q); assign q = n / d; endmodule
module j4(input clk, input [7:0] a, output logic [7:0] y, z); wire [7:0] t; dv u(.n(a), .d(a), .q(t)); always_ff @(posedge clk) y <= t; wire [7:0] b = a; always_ff @(posedge clk) z <= a / b; endmodule
