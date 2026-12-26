// t - clk=2
module t(input clk, input signed [63:0] a, b, input u, output reg [127:0] p, output reg [63:0] q, r, output reg c); wire signed [64:0] ea={a[63]&~u,a}, eb={b[63]&~u,b}; always @(posedge clk) begin p<=ea*eb; if(b!=0 && !(b==-1)) begin q<=u?$unsigned(a)/$unsigned(b):a/b; r<=u?$unsigned(a)%$unsigned(b):a%b; end c<=u?$unsigned(a)<$unsigned(b):a<b; end endmodule
