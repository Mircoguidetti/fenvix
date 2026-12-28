module s(input clk, input d, output logic q); assign q=~d; endmodule
module k15(input clk, input [7:0] a, output logic [7:0] y); logic m[2]='{1,1}; logic d=0; always_ff @(posedge clk) d<=~d; s u(clk,d,m[1]); initial y=3; always @(posedge m[1]) begin y<=y+a; end endmodule
