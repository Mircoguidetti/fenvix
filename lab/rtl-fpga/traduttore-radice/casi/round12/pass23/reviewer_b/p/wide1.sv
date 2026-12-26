module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [99:0] p,q; logic [99:0] u; always_comb begin p={sa,w,a,b,w,a[3:0],b}; q={sb,b,w,w,20'(a*b)}; u=p>>>{i,j}; y={p<q, p>q, p<=-100'sd5, p==q, u[60:5]}; end
logic [199:0] z; always_comb begin z={{100{p[99]}},p}; z=z>>{i,j}; r={p[99]!=q[99]?p[99]:p[98:0]<q[98:0], p[99]!=q[99]?q[99]:p[98:0]>q[98:0],p[99]&&p[98:0]<=99'h7fffffffffffffffffffffffb,p==q,z[60:5]}; end

endmodule
