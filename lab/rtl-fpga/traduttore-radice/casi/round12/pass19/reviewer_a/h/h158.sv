module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t(input clk, input [7:0] a, input [6:0] i, output logic [7:0] o);
 wire [99:0] k = 100'he38720dc4fed877c3f1b5de5b; wire [6:0] n = 99; wire signed [7:0] z0 = 0; wire signed [7:0] mn = -128; wire signed [7:0] m1 = -1; wire signed [31:0] im = 32'h80000000, i1 = -1; wire [7:0] sh = 40;
 function automatic [7:0] f(input [7:0] x); return x ^ 5; endfunction task automatic tk(input [7:0] x, output [7:0] y); y = x + 2; endtask 
 wire r = (k[i +: 8] ^ k[3 +: 8]) == 8'hff; always_ff @(posedge clk or posedge r) if (r) o <= 0; else o <= a;
endmodule
