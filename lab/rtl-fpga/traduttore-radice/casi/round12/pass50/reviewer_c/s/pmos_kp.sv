
module pmos_kp (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
tri1 w; assign w = v ? 1'b0 : 1'bz; assign y = {15'b0, w};
endmodule
