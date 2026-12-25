module ib6(input clk, input [7:0] a,b,c, output logic [31:0] y, z, output logic [7:0] w, output logic [31:0] q);
 wire [31:0] t = {32{a<b}}; assign y = {t[31:24], c, t[7:0], c}; assign z = 32'(t[31:4]); assign w = 8'(t >> 24); assign q = {4'h0, {28{a<b}}} >> c[2:0];
endmodule
