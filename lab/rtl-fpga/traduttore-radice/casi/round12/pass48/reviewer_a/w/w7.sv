module t(input logic clk, rst, input logic [7:0] a, output logic [7:0] y);
logic [7:0] t; always_ff @(posedge clk) t <= a; assign y = t;
endmodule
