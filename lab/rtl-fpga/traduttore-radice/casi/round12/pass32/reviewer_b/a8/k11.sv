module s(input clk, output logic q=1); always_ff @(posedge clk) q<=~q; endmodule
module k11(input clk, input [7:0] a, output logic [7:0] y); logic m[0:1]='{0,0}; s u(clk,m[1]); initial y=3; always @(posedge m[1]) begin y<=y+a; end endmodule
