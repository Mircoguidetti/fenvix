
module tern_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [7:0] p [2], q [2], r [2]; assign p = '{d[7:0], d[15:8]}, q = '{e[7:0], e[15:8]}; assign r = v ? p : q; assign y = {r[0], r[1]};
endmodule
