// if explicit type leaves literals
package p; typedef enum logic [1:0] {IDLE, RUN} s_t; endpackage package q; typedef enum logic [2:0] {RUN, IDLE} s_t; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; import q::s_t; s_t s; assign s = s_t'(a); assign g = s; assign h = a[2:0]; endmodule
