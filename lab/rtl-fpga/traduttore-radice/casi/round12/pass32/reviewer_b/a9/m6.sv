module s(output logic [7:0] q); assign q=8'h5a; endmodule
module m6(input clk, input en, output logic [7:0] r0); logic [7:0] m[2]='{8'h11,8'h22}; s u(.q(m[0])); always_latch if(en) r0=m[0]; endmodule
