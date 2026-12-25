module ic5(input clk, input [7:0] a,b, input [5:0] s, input [31:0] e, output logic [95:0] y, z, w);
 assign y = {e, e, ~32'(a<b)}; assign z = {{40{a<b}}, 32'(~32'(a==b))}; assign w = {{2{e}}, {32{a<b}}};
endmodule
