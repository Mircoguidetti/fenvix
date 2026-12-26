//# s7
package p; localparam W = 4; typedef enum {A, B} e; function automatic int f(input int x); return x + 1; endfunction endpackage
package q; localparam W = 6; typedef enum {C, A} e; function automatic int f(input int x); return x + 2; endfunction endpackage
module t (input clk, input [15:0] a, output [31:0] o); import p::*; import q::W; import q::A; import q::f; assign o = {8'(W), 8'(A), 16'(f(a))}; endmodule
