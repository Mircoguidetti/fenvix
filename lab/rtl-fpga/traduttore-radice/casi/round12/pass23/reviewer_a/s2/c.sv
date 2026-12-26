//# c
package p; typedef enum logic [1:0] {A, B} e; endpackage
module t (input clk, input [15:0] a, output [31:0] o); import p::*; wire [7:0] y = A; typedef enum logic [2:0] {B = 5, A = 7} f; wire [7:0] x = A; assign o = {x, y, 8'(B)}; endmodule
