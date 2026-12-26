// v3 dup param in concat replicate zero
module t(input clk, input [7:0] a, output [15:0] g, h); localparam N = 0; assign g = {{N{1'b1}}, a}; assign h = a; endmodule
