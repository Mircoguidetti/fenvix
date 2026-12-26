module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t(input clk, input [7:0] a, input [6:0] i, output logic [7:0] o);
 wire [99:0] k = 100'hec439f34ac963cfe0afae5a3b; logic [6:0] n = 97; always_ff @(posedge clk) n <= n; wire signed [7:0] z0 = 0; wire signed [7:0] mn = -128; wire signed [7:0] m1 = -1; wire signed [31:0] im = 32'h80000000, i1 = -1; wire [7:0] sh = 40;
 function automatic [7:0] f(input [7:0] x); return x ^ 5; endfunction task automatic tk(input [7:0] x, output [7:0] y); y = x + 2; endtask 
 always_ff @(posedge clk) begin if (a[1]) o <= 1; if (a[2:1] == 2) o <= k[97 +: 8]; end
endmodule
