primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_st2(input [15:0] v, output [15:0] y, z, output [10:0] w); assign y = {<<4{v}}; assign z = {<<8{v}}; assign w = {<<3{v[10:0]}}; endmodule //S v=4660 //O y,z,w //W 4321 3412 ; v[10:0]=0x234=01000110100 -> from the right by 3: 100 110 000... (3 slices 100,110,000 then 01)=10011000001=4c1
