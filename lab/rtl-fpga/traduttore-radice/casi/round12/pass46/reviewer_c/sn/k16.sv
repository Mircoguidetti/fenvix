module k16(input clk, a, b, output logic q); // gates
wire x, y, z; and g1(x, a, b); nor #1 g2(y, a, b); xor g3(z, x, y); bufif1 g4(w, z, a); wire w; always_ff @(posedge clk) q <= z; endmodule
