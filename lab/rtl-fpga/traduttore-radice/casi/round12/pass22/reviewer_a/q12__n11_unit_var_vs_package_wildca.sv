// n11 $unit var vs package wildcard: module uses unit; unit declared and wildcard at unit
package p; localparam W = 3; endpackage
import p::*; localparam W = 9;
module t(input [7:0] a, output logic [7:0] g, h); assign g = a + W; assign h = a + 9; endmodule
