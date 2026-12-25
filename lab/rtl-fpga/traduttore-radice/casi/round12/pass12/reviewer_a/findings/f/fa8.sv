module fa8(input clk, input a, b, c, output y, z, output [3:0] w, output logic q);
 and g0(y, a, ~b, c); bufif1 g1(z, a, b); bufif0 g2(z, c, b); nand g3[3:0](w, {a,b,c,a}, 4'b1011); primu u(q, a, b, c);
endmodule
primitive primu(q, a, b, c); output q; input a, b, c; table 0 0 ? : 0; 0 1 1 : 1; 0 1 0 : 0; 1 ? 0 : 1; 1 0 1 : 0; 1 1 1 : 1; endtable endprimitive
