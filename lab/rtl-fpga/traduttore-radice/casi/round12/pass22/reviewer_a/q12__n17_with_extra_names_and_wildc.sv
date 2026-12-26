// n17 .* with extra names and wildcard import
package p; localparam x = 9; endpackage
module sub(input [7:0] a, input [7:0] x, output [7:0] g); assign g = a + x; endmodule
module t(input [7:0] a, output logic [7:0] g, h); wire [7:0] x = a; sub u(.*); assign h = a + a; endmodule
