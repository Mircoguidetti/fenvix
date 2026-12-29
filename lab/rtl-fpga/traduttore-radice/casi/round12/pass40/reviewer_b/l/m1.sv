module m1(input en, input [7:0] d, output logic q, output logic [2:0] w);
 logic m [0:17000];
 always_latch if (en) for (int i=0;i<=17000;i++) m[i]=d[i%8];
 assign q=m[5]; assign w={m[17000],m[9],m[16999]};
endmodule
