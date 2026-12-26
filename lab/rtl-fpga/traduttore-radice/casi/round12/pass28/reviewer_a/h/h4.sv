module h4(input [15:0] a, input [2:0] i, output [15:0] y, z, w, v);
 logic [8:1] EN; assign EN = a[7:0]; 
 assign y = EN[0] ? 1 : 2; assign z = EN[i] ? 1 : 2; assign w = EN[9] ? 1 : 2; assign v = (EN[0] == 1'b1) ? 3 : 4;
endmodule
