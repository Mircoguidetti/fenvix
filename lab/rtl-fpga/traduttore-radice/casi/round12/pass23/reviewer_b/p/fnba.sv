module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q,p; function automatic logic [7:0] g(input logic [7:0] x); return x+3; endfunction logic [7:0] m[4]; always_ff @(posedge clk) begin q<=g(p); p<=g(q); m[g(a)&3]<=g(m[b[1:0]]); end logic [7:0] q1,p1,n[4]; always_ff @(posedge clk) begin q1<=p1+3; p1<=q1+3; n[2'(a+3)]<=n[b[1:0]]+3; end always_ff @(posedge clk) begin y<={q,p,m[i[1:0]]}; r<={q1,p1,n[i[1:0]]}; end

endmodule
