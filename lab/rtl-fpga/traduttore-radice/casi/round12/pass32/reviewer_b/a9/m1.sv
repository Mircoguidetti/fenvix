module s(output logic [7:0] q); assign q=8'h5a; endmodule
module m1(input clk, output logic [7:0] r0); logic [7:0] m=8'h11; s u(.q(m)); initial r0=m; always_ff @(posedge clk) r0<=r0+m; endmodule
