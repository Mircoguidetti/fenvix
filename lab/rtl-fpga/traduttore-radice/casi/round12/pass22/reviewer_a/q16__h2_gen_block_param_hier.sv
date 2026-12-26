// h2 gen block param hier
module t(input [7:0] a, output [15:0] g, h); for (genvar i = 0; i < 4; i++) begin : b localparam Q = i * 3 + 1; wire [Q-1:0] w = a; end assign g = b[2].Q + b[3].w + b[1].w; assign h = 7 + a + a[3:0]; endmodule
