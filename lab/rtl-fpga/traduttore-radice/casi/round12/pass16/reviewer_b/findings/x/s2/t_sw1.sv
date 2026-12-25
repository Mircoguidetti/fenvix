module t_sw1(input clk, input [7:0] d, output logic [3:0] a, b); always @(posedge clk) begin {a, b} <= {b, a} ^ d; end endmodule //S clk=0,d=18;clk=1;clk=0;clk=1 //O a,b //W 1 2; 2^1=3,1^2=3
