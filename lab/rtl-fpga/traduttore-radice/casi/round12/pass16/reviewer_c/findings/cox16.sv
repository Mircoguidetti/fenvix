module cox16(input clk, input signed [31:0] xi, yi, zi, output logic signed [31:0] o);
 wire signed [31:0] x0 = xi, y0 = yi, z0 = zi;
 wire signed [31:0] x1, y1, z1; stage #(0, 32'd843314856) s0(x0, y0, z0, x1, y1, z1);
 wire signed [31:0] x2, y2, z2; stage #(1, 32'd421657428) s1(x1, y1, z1, x2, y2, z2);
 wire signed [31:0] x3, y3, z3; stage #(2, 32'd210828714) s2(x2, y2, z2, x3, y3, z3);
 wire signed [31:0] x4, y4, z4; stage #(3, 32'd105414357) s3(x3, y3, z3, x4, y4, z4);
 wire signed [31:0] x5, y5, z5; stage #(4, 32'd52707178) s4(x4, y4, z4, x5, y5, z5);
 wire signed [31:0] x6, y6, z6; stage #(5, 32'd26353589) s5(x5, y5, z5, x6, y6, z6);
 wire signed [31:0] x7, y7, z7; stage #(6, 32'd13176794) s6(x6, y6, z6, x7, y7, z7);
 wire signed [31:0] x8, y8, z8; stage #(7, 32'd6588397) s7(x7, y7, z7, x8, y8, z8);
 wire signed [31:0] x9, y9, z9; stage #(8, 32'd3294198) s8(x8, y8, z8, x9, y9, z9);
 wire signed [31:0] x10, y10, z10; stage #(9, 32'd1647099) s9(x9, y9, z9, x10, y10, z10);
 wire signed [31:0] x11, y11, z11; stage #(10, 32'd823549) s10(x10, y10, z10, x11, y11, z11);
 wire signed [31:0] x12, y12, z12; stage #(11, 32'd411774) s11(x11, y11, z11, x12, y12, z12);
 wire signed [31:0] x13, y13, z13; stage #(12, 32'd205887) s12(x12, y12, z12, x13, y13, z13);
 wire signed [31:0] x14, y14, z14; stage #(13, 32'd102943) s13(x13, y13, z13, x14, y14, z14);
 wire signed [31:0] x15, y15, z15; stage #(14, 32'd51471) s14(x14, y14, z14, x15, y15, z15);
 wire signed [31:0] x16, y16, z16; stage #(15, 32'd25735) s15(x15, y15, z15, x16, y16, z16);
 wire signed [31:0] scale = zi; wire signed [31:0] q = x16 / scale;
 always_ff @(posedge clk) o <= q;
endmodule
module stage #(parameter int I = 0, parameter signed [31:0] T = 0)(input signed [31:0] x, y, z, output signed [31:0] xo, yo, zo);
 assign xo = z[31] ? x + (y >>> I) : x - (y >>> I);
 assign yo = z[31] ? y - (x >>> I) : y + (x >>> I);
 assign zo = z[31] ? z + T : z - T;
endmodule
