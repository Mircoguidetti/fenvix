module t(input [3:0] a, output logic o, p); assign o = a > 4'b1x00; assign p = (a & 4'bxx11) == 4'b0011; endmodule
