// t - clk=2
module t(input clk, input [1:0] a, b, input [3:0] x, output logic [3:0] o, output logic p, output logic [1:0] q); always_comb begin priority case(1'b1) x[0]: o=1; x[1]: o=2; x[2]: o=4; default: o=8; endcase unique0 case({a,b}) 4'h1,4'h5: p=1; 4'hf: p=0; default: p=x[3]; endcase if(a==b) q=a; else if(a>b) q=b; else q=~a; end endmodule
