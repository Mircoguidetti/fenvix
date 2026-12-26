// ==ret_ord
module t(input clk, input [7:0] a, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] nxt(input [7:0] x); n = n + x; return n; endfunction
function automatic [7:0] g(input [7:0] x); return n + nxt(x); endfunction
always_ff @(posedge clk) q = g(a);
endmodule
// ==ret_ord2
module t(input [7:0] a, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] g(input [7:0] x); logic [7:0] i; i = x; return i + i++; endfunction
always_comb begin q = g(a); n = 0; end
endmodule
// ==ret_ord3
module t(input [7:0] a, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] g(input [7:0] x); logic [7:0] i; i = x; g = i + i++; endfunction
always_comb begin q = g(a); n = 0; end
endmodule
// ==pow_case
module t(input signed [3:0] x, input [7:0] u, output reg q);
always_comb case (u) x**2: q = 1; default: q = 0; endcase
endmodule
// ==pow_case2
module t(input signed [3:0] x, input [7:0] u, output reg q);
always_comb case (x**2) u: q = 1; default: q = 0; endcase
endmodule
// ==sign_case
module t(input signed [3:0] x, input [7:0] u, output reg q, output r);
always_comb case (x) u: q = 1; default: q = 0; endcase
assign r = x == u;
endmodule
// ==turn_pin
module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
module t(input [3:0] a, output [7:0] q);
s u(.x(8'({<<{a}})), .y(q));
endmodule
// ==turn_fn
module t(input [3:0] a, output [7:0] q);
function [7:0] f(input [7:0] x); f = x; endfunction
assign q = f(8'({<<{a}}));
endmodule
// ==turn_ret
module t(input [3:0] a, output [7:0] q);
function [7:0] f(input [3:0] x); return 8'({<<{x}}); endfunction
assign q = f(a);
endmodule
// ==turn_pin2
module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
module t(input [3:0] a, output [7:0] q);
s u(.x({<<{a}}), .y(q));
endmodule
// ==turn_op
module t(input [3:0] a, output [7:0] q);
assign q = {<<{a}} + 8'd0;
endmodule
// ==self_fn
module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
typedef logic [7:0] arr [0:2];
function automatic arr sh(input arr x, input [7:0] d); sh = '{d, x[0], x[1]}; endfunction
always_ff @(posedge clk) begin v = sh(v, a); q <= v[2]; end
endmodule
// ==self_concat
module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
always_ff @(posedge clk) begin {v[0], v[1], v[2]} = {a, v[0], v[1]}; q <= v[2]; end
endmodule
// ==self_stream
module t(input clk, input [23:0] a, output reg [23:0] q);
logic [7:0] v [0:2];
always_ff @(posedge clk) begin v[0]=a[7:0]; v[1]=a[15:8]; v[2]=a[23:16]; v = '{v[2],v[1],v[0]}; q <= {v[0],v[1],v[2]}; end
endmodule
// ==self_task
module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [0:2];
task automatic sh(ref logic [7:0] x [0:2], input [7:0] d); x = '{d, x[0], x[1]}; endtask
always_ff @(posedge clk) begin sh(v, a); q <= v[2]; end
endmodule
