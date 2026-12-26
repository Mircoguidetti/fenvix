// t5 localparam with type()
module t(input [7:0] a, output [7:0] g, h); localparam logic signed [7:0] M = -5; localparam N = type(M)'(300) >> 1; assign g = a ^ N; assign h = a ^ 22; endmodule
