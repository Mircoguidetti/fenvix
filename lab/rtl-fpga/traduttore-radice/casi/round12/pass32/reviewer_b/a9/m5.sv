module s(output logic [7:0] q); assign q=8'h5a; endmodule
module m5(input clk, output logic [7:0] r0); logic [7:0] m[2]; initial m[1]=8'h22; s u(.q(m[0])); initial r0=m[0]; always_ff @(posedge clk) r0<=r0+m[1]; endmodule
