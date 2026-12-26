// h7 genblk conflict
module t(input [7:0] a, output [7:0] g, h); wire genblk1; if (1) begin wire [7:0] x = a + 1; end assign g = genblk01.x; assign h = a + 1; assign genblk1 = 0; endmodule
