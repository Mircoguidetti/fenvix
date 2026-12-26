//# j3
module t(input clk, input [7:0] a, output [95:0] o); genvar i; for (i=0;i<2;i++) begin: g localparam X = {i, 4'h3}; assign o[i*40 +: 40] = X; end assign o[95:80] = a; endmodule
