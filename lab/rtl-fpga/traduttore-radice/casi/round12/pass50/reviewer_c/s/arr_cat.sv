
module arr_cat (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0] p [4]; always_ff @(posedge clk) p <= {p[1:3], d[3:0]}; assign y = {p[0], p[1], p[2], p[3]};
endmodule
