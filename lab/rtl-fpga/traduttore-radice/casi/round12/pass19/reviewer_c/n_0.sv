// ==fp_name
module s(input [3:0] cfg, output [3:0] y); assign y = ~cfg; endmodule
module t(input clk, input [11:0] a, input [7:0] b, output reg [7:0] q, output [3:0] y);
wire [11:0] cfg = a; always @(posedge clk) q <= cfg[15:8] + b;
s u(4'd3, y);
endmodule
// ==st_pin
module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
module t(input [3:0] a, output [7:0] p, q);
s u(.x({<<{a}}), .y(p)); assign q = {<<{a}};
endmodule
// ==st_arg
module t(input [3:0] a, output [7:0] p, q);
function [7:0] f(input [7:0] x); f = x; endfunction
assign p = f({<<{a}}); assign q = {<<{a}};
endmodule
// ==amac
`define CHECK(c) assert (c);
module t(input clk, input ok, en, output reg [3:0] n);
always @(posedge clk) if (en) `CHECK(ok) else n <= n + 1;
endmodule
