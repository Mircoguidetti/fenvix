// list_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); logic [1:0][1:0][3:0] m; m = '{default: 4'(x)}; return m; endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(3); endmodule
