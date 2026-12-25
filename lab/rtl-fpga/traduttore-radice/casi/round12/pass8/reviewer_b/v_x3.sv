module t(input clk, input a, input [95:0] m, output [99:0] y, output [98:0] z); assign y = {m ~^ {95'd0,a}, 4'h3}; wire [95:0] k = ~{95'd0, a}; assign z = {3'd1, k} << 1; endmodule
