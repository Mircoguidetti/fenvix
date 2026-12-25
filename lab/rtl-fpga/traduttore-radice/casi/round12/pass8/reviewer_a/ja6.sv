module ja6(input clk, input [2:0] i,j, input we, input [31:0] a, b, output logic [63:0] y, z, w, output logic [32:0] c);
 assign y = {32'(a == b) - 32'd1, a[15:0]}; assign z = {1'b0, 32'(a<b) - 32'(b<a)}; assign w = {32'(a<b) - 32'(b<a), 1'b0}; assign c = {{32{a[0]}}, b[0]};
endmodule
