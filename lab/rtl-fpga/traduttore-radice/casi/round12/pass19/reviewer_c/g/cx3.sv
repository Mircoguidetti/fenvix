module t(input [3:0] a, output q, r, s);
assign q = a === 4'b1x00; assign r = a !== 4'bxxxx; assign s = a[0] === 1'bx;
endmodule
