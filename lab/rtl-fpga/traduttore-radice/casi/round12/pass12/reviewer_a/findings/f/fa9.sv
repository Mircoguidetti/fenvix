module fa9(input clk, input [15:0] a, output logic [15:0] y, output [15:0] z, output logic [15:0] w, output [15:0] v);
 assign y = {<<4{a}}; assign z = {<<{a[7:0], a[15:8]}}; always_comb {<<8{w}} = a; assign v = {<<3{a}};
endmodule
