module t(input clk, input [255:0] a, b, input [7:0] s, input c, output logic [255:0] y, z, output logic co, lt);
 assign {co,y} = a + b + 257'(c); assign z = c ? a >> s : a <<< s; assign lt = $signed(a) < $signed(b);
endmodule
