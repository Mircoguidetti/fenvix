module latbig(input en, input [14:0] a, input d, input [14:0] ra, output logic q);
 logic m [0:20000];
 always_latch if (en) m[a] = d;
 assign q = m[ra];
endmodule
