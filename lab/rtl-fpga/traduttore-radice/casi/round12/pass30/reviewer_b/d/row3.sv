// t - clk=2
module sub(input logic [7:0] x[4], input logic [1:0] a, output logic [7:0] y[4], output logic [9:0] s); always_comb begin s=0; foreach(x[i]) begin s+=x[i]; y[3-i]=x[i]; end y[a]=8'hee; end endmodule
module t(input clk, input [1:0] a, input [7:0] d, output logic [9:0] s0,s1, output logic [7:0] q); logic [7:0] m[2][4], o[2][4]; always_ff @(posedge clk) begin m[0][a]<=d; m[1]<=o[0]; end sub u0(.x(m[0]),.a(a),.y(o[0]),.s(s0)); sub u1(m[1],a,o[1],s1); assign q=o[1][a+1]; endmodule
