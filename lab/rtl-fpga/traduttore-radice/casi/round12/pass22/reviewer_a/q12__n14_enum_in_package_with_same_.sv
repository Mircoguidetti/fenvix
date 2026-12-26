// n14 enum in package with same literal names as local enum
package p; typedef enum logic [1:0] {A, B} e; endpackage
module t(input [7:0] a, output logic [7:0] g, h); import p::*; typedef enum logic [1:0] {B = 2, A = 3} e; e x; assign x = A; assign g = x + p::B; assign h = 4; endmodule
