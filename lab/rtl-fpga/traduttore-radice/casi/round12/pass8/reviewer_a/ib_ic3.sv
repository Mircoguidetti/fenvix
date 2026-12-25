module ic3(input clk, input [7:0] a,b,c, output logic [63:0] y, z, w);
 assign y = c[0] ? {24'h0, a, {32{a<b}}} : 64'h1; assign z = 64'(c[0] ? {32{a<b}} : 32'(~32'(a==b))); assign w = 64'(c[0] ? {32{a<b}} : {a,b,c,a});
endmodule
