module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t(input clk, input [7:0] a, input [6:0] i, output logic [7:0] o);
 logic [15:0] k; always_ff @(posedge clk) k <= {16{1'b1}} ^ a; wire [6:0] n = 15; wire signed [7:0] z0 = 0; wire signed [7:0] mn = -128; wire signed [7:0] m1 = -1; wire signed [31:0] im = 32'h80000000, i1 = -1; wire [7:0] sh = 40;
 function automatic [7:0] f(input [7:0] x); return x ^ 5; endfunction task automatic tk(input [7:0] x, output [7:0] y); y = x + 2; endtask function automatic [7:0] g(input [7:0] x); if (x[0]) return x; return k[15 +: 8]; endfunction
 assign o = g(a);
endmodule
