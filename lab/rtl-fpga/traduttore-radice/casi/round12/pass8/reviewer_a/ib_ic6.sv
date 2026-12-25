module ic6(input clk, input [7:0] a,b, input [5:0] s, input [31:0] e, output logic [63:0] y, z, w);
 assign y = {{20{a<b}}, 12'(e), {32{a==b}}}; assign z = {40'(e), 24'({24{a<b}})}; assign w = 64'(({32{a<b}} + 32'd1) >> 0) + 64'({32{a<b}} - 32'(a==b));
endmodule
