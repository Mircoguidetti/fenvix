primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_sh1(input [7:0] a, input signed [3:0] b, output [7:0] y, z, w); assign y = a << b; assign z = $signed(a) >>> b; assign w = a >> b; endmodule //S a=129,b=15;a=129,b=1 //O y,z,w //W 0 ff 0 ; 2 c0 40
