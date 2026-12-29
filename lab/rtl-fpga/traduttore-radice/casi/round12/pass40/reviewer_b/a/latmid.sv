module latmid(input en, input [11:0] a, input [31:0] d, input [11:0] ra, output logic [31:0] q);
 logic [31:0] m [0:4095];
 always_latch if (en) m[a] = d;
 assign q = m[ra];
endmodule
