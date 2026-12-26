// lit3
module t(input [7:0] a, output logic [39:0] g, h); assign g = 32'hffff_ffff + a; assign h = 40'hffffffff + a; endmodule
