module t(input [3:0] a, output q, r);
assign q = (a[0] ? 1'bx : 1'b1) === 1'b1; assign r = $isunknown(a);
endmodule
