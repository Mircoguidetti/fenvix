// n9 pkg function reading pkg param of the same name as module's
package p; parameter W = 3; function automatic logic [7:0] f(input logic [7:0] x); return x + W; endfunction endpackage
module t(input [7:0] a, output logic [7:0] g, h); localparam W = 100; import p::f; assign g = f(a); assign h = a + 3; endmodule
