// cast_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); logic [3:0][7:0] v; v = x; return 8'(v >> 4); endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(32'h12345678); endmodule
