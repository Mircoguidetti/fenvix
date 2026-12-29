module t(input clk, input signed [2:0] n, input [15:0] d, output reg [1:0] y); typedef struct packed {logic [3:-4][1:0] a;} s; s v; assign v=d; always @(posedge clk) y<=v.a[n]; endmodule
