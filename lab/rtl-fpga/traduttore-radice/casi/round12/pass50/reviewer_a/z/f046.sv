module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [3:0] m [2]; always_comb begin m[0] = a[3:0]; m[1] = a[7:4]; if (a[0]) m[0:1] = '{m[1], m[0]}; y = {m[1],m[0]}; end
endmodule
