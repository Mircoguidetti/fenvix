module t(input [7:0] a, output [7:0] y, output z); parameter [3:0] A[0:3] = '{1,3,5,7}; assign y = A[a[1:0]] * A[3 - a[3:2]]; assign z = (a inside {8'h1?, [8'h40:8'h4f], 3}); endmodule
