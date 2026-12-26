module h5(input [15:0] a, input [2:0] i, output [15:0] y, z, w, v);
 logic [70:1] EN; assign EN = {5{a}};
 assign y = EN[0] ? 1 : 2; assign z = EN[-3] ? 1 : 2; assign w = EN[71] ? 1 : 2; assign v = (EN[0 +: 3] == 3'b1) ? 3 : 4;
endmodule
