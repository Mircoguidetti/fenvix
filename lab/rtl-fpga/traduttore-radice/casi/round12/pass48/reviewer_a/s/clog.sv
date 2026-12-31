
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
localparam W = $clog2(100); localparam D = $bits(a) / W; assign y = {W'(a), 1'(D)};
endmodule
