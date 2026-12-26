// product
module t(input [7:0] a, output [31:0] g, h); localparam logic [7:0] SIZE [2] = '{8'd100, 8'd80}; localparam int TOTAL = SIZE.product(); assign g = TOTAL; assign h = 8'(8000); endmodule
