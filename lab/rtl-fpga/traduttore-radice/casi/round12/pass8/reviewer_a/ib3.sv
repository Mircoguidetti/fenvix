module ib3(input clk, input [7:0] a,b,c, output logic [95:0] y, z, w);
 assign y = {3{32'(-32'(a<b))}}; assign z = 96'({32{a<b}} ^ 32'(c<b)); assign w = 96'({32{a<b}}) << 8;
endmodule
