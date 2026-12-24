// -2147483648 / -1 with constants that arrive through a port, and x / x with x = 0 through two wires
module dv(input signed [31:0] m, input signed [31:0] n, output signed [31:0] q); assign q = m / n; endmodule
module divide_const(input clk, input [7:0] a, output [31:0] q, output reg [7:0] r); dv u(32'h80000000, -32'sd1, q); wire [7:0] x = a, y = a; always @(posedge clk) r <= x / y; endmodule
