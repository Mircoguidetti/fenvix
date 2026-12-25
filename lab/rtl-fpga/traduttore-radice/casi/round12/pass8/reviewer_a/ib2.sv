module ib2(input clk, input [7:0] a,b,c, output logic [63:0] y, z, w);
 assign y = {2{32'(-32'(a<b))}}; assign z = {2{ {32{a<b}} ^ 32'(c<b) }}; assign w = 64'({32{a<b}}) << 8;
endmodule
