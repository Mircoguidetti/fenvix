// casein_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; case (s) inside [-4'sd2:4'sd2]: return 1; default: return 0; endcase endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(1); endmodule
