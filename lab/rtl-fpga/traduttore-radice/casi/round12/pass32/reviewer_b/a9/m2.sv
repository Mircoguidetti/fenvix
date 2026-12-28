module s(output logic [7:0] q); assign q=8'h5a; endmodule
module m2(input clk, output logic [7:0] r0); logic [1:0][7:0] m=16'h1122; s u(.q(m[0])); initial r0=m[0]; always_ff @(posedge clk) r0<=r0+m[1]; endmodule
