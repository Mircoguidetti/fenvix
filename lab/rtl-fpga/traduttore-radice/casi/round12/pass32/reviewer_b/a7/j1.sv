module s(input [7:0] a, output logic [7:0] q); assign q=a^8'h5a; endmodule
module j1(input clk, input [7:0] a, output logic [7:0] r0,r1,y); logic [7:0] m[0:1]='{8'h11,8'h22}; s u(.a,.q(m[0])); initial begin r0=m[0]; r1=m[1]; end always_ff @(posedge clk) begin r0<=r0+1; y<=m[0]^m[1]; r1<=r1^y; end endmodule
