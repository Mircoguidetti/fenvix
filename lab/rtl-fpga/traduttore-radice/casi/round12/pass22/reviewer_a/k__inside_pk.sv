// inside_pk
package p; function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {4'd15, 4'd2}; endfunction endpackage
module t(input [7:0] a, output [31:0] g); assign g = {24'b0, a} ^ Q; localparam logic [31:0] Q = p::f(15); endmodule
