module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t(input clk, input [7:0] a, input [6:0] i, output logic [7:0] o);
 wire [63:0] k = {8{a}}; logic [6:0] n = 58; always_ff @(posedge clk) n <= n; wire signed [7:0] z0 = 0; wire signed [7:0] mn = -128; wire signed [7:0] m1 = -1; wire signed [31:0] im = 32'h80000000, i1 = -1; wire [7:0] sh = 40;
 function automatic [7:0] f(input [7:0] x); return x ^ 5; endfunction task automatic tk(input [7:0] x, output [7:0] y); y = x + 2; endtask 
 logic [7:0] m [8]; always_ff @(posedge clk) m[a[2:0]] <= a; assign o = m[3'(8'((a - a) / (z0 + 0)))];
endmodule
