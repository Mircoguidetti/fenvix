module t(input [7:0] i, input [6:0] k, input [99:0] f, output o, p, q); assign o = i[6:0] < 100 ? f[i] : 1'b0; assign p = i < 100 ? f[i] : 1'b0; assign q = f[i];
endmodule
