module s(output logic [7:0] q); assign q=8'h5a; endmodule
module m4(input clk, output logic [7:0] r0); logic [7:0] m[2]='{8'h11,8'h22}; s u(.q(m[0])); s v(.q(m[1])); initial r0=m[0]; always_ff @(posedge clk) r0<=r0+m[1]; endmodule
