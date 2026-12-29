module t(input clk, input [2:0] n, input [8:1] w, output [3:0] y); for (genvar g=0; g<4; g++) begin localparam logic [2:0] K = g; assign y[g] = w[n + K]; end endmodule
