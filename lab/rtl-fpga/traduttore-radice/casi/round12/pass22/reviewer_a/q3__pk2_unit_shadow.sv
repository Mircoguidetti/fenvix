// pk2 unit shadow
localparam X = 9;
module t(input [7:0] a, output [7:0] g, h); wire [7:0] y = X + a; localparam Y = 1; if (1) begin : b localparam X = 4; assign g = X + a; end assign h = a + 4; endmodule
