module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t(input clk, input [7:0] a, input [6:0] i, output logic [7:0] o);
 wire [39:0] k = 40'h9e822a87dc; logic [6:0] n = 37; always_ff @(posedge clk) n <= n; wire signed [7:0] z0 = 0; wire signed [7:0] mn = -128; wire signed [7:0] m1 = -1; wire signed [31:0] im = 32'h80000000, i1 = -1; wire [7:0] sh = 40;
 function automatic [7:0] f(input [7:0] x); return x ^ 5; endfunction task automatic tk(input [7:0] x, output [7:0] y); y = x + 2; endtask 
 always_comb begin o = 0; for (int q = 0; q < 8 && q < (8'(mn / m1) & 7); q++) o = o + a; end
endmodule
