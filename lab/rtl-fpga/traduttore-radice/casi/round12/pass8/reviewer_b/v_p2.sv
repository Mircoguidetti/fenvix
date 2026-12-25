module t #(parameter B=2)(input clk, input [5:0] n, output [63:0] y); localparam logic [63:0] R=B; assign y = R**n; endmodule
