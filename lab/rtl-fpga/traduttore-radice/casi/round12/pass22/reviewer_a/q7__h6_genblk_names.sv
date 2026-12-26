// h6 genblk names
module t(input [7:0] a, output [7:0] g, h); if (1) wire [7:0] x = a + 1; if (1) begin wire [7:0] x = a + 2; end assign g = genblk1.x + genblk2.x; assign h = a + a + 3; endmodule
