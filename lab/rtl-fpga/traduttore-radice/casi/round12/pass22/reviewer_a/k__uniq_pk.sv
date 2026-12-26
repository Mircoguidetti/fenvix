// uniq_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); int r; r = 0; unique if (x[0]) r = 1; else if (x[1]) r = 2; else r = 3; return r; endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(3); endmodule
