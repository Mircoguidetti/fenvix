// pk1m enum literals clash
package p; typedef enum logic [1:0] {IDLE, RUN} s_t; endpackage package q; typedef enum logic [1:0] {RUN, IDLE} s_t; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; import q::IDLE; assign g = IDLE; assign h = 1; endmodule
