// t6 type(M)'(x+1) in localparam untyped
module t(input [7:0] a, output [7:0] g, h); localparam logic signed [7:0] M = -5; localparam type(M) N = type(M)'(M + 1); assign g = a ^ N; assign h = a ^ 8'hfc; endmodule
