module t(input logic clk, input logic [2:0] a, input logic [1:0] z, input logic d, input logic [15:0] w, output logic [15:0] y);  logic [11:-4] v; assign v = w; assign y = v[$signed(a)]; endmodule
