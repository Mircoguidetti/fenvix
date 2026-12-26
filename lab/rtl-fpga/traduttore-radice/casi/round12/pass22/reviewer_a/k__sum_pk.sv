// sum_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); logic [3:0] m [2]; m[0] = x; m[1] = x; return m.sum(); endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(9); endmodule
