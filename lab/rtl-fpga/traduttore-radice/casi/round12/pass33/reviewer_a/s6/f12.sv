module t(input clk, input [99:0] a, output logic [3:0] n, output [99:0] z); wire [99:0] w = a ^ {a[0], a[99:1]}; assign z = w + 1; always @(w) n = n + 1; endmodule
