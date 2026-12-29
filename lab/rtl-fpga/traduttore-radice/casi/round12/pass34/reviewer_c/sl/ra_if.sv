module sx(input [3:0] i); wire [3:0] y = i + 1; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [3:0] z);
reg [3:0] m [0:3]; always @(posedge clk) m[b[1:0]] <= a; wire [7:0] v = {b,a}; struct packed {logic [3:0] f, g;} s; assign s = {a,b}; reg [3:0] r; always @(posedge clk) r <= a ^ r; wire [3:0] c = a & b; localparam K = 2; sx u(a); function [3:0] fn(input [3:0] x); fn = x + 1; endfunction
always @(a or r[0]) if (a[0]) z = b; else z = r;
endmodule
