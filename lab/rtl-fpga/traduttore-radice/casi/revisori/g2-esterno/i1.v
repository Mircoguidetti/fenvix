module t(input clk, input a, input [3:0] x, output [3:0] y, z); reg [3:0] n, m; always @(posedge clk) begin automatic logic [3:0] k; if (a) k = x; n <= k; end assign y = n;
 function automatic [3:0] f(input a, input [3:0] x); logic [3:0] k; if (a) k = x; f = k ^ 4'd3; endfunction always @(posedge clk) m <= f(a,x); assign z = m; endmodule
