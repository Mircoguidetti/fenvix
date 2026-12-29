module t(input logic clk, input logic [7:0] a, output logic [7:0] y); localparam P = 8'hF0; localparam signed [3:0] Q = 4'hF; localparam R = Q; assign y = a & P | (a > Q) | (R < 0); endmodule
