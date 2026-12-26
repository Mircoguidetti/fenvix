// rep_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); int n; n = 0; repeat (x[1:0] + 2'd2) n++; return n; endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(3); endmodule
