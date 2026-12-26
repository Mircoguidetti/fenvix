//# j4
package p; parameter A = 4; localparam B = 7; localparam T = {A, B, 8'h3}; endpackage
module t(input clk, input [7:0] a, output [95:0] o); assign o = p::T + a; endmodule
