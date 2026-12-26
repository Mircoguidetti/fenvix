module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] p,q; always_comb begin int k; p=a; q=b; p+=q; q-=p; p<<=1; q>>=2; p^=q; q|=i; p&=~q; q*=3; q%=100; y={p,q}; end
logic [7:0] p1,q1,p2,q2,p3; always_comb begin p1=a+b; q1=b-p1; p2=p1*2; q2=q1/4; p3=p2^q2; q2=q2|i; r={8'(p3&~q2),8'(8'(q2*3)%100)}; end

endmodule
