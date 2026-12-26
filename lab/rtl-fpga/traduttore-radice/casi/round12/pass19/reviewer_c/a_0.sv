// ==pe_if
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'hA5; 
always @(posedge clk) if (w[10:3] == 8'h14) q <= d; else q <= q + 1;
endmodule
// ==pe_case
module t(input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'hA5;
always_comb case (w[11:4]) 8'h0a: q = d; default: q = ~d; endcase
endmodule
// ==pe_pin
module s(input [7:0] x, input [7:0] d, output [7:0] y); assign y = x ^ d; endmodule
module t(input [7:0] d, output [7:0] q);
wire [7:0] w = 8'hA5;
s u(.x(w[11:4]), .d(d), .y(q));
endmodule
// ==pe_fn
module t(input [7:0] d, output [7:0] q);
wire [7:0] w = 8'hA5;
function [7:0] f(input [7:0] a, input [7:0] b); f = a + b; endfunction
assign q = f(w[11:4], d);
endmodule
// ==pe_idx
module t(input clk, input [7:0] d, output reg [15:0] q);
wire [7:0] w = 8'hA5; 
always @(posedge clk) q[w[8:5]] <= d[0];
endmodule
// ==divzero_if
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'h0;
always @(posedge clk) if ((w / w) == 8'd1) q <= d; else q <= ~d;
endmodule
// ==divzero_case
module t(input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'h0;
always_comb case (w % w) 8'd0: q = d; default: q = ~d; endcase
endmodule
// ==divzero_pin
module s(input [7:0] x, input [7:0] d, output [7:0] y); assign y = x ^ d; endmodule
module t(input [7:0] d, output [7:0] q);
wire [7:0] w = 8'h0;
s u(.x(w / w), .d(d), .y(q));
endmodule
// ==calldiv
module t(input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = 8'd0 / f(a); n = c; end
endmodule
// ==callmod
module t(input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = f(a) % 8'd1; n = c; end
endmodule
// ==callsh
module t(input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = 8'd0 >> f(a); n = c; end
endmodule
// ==callsub
module t(input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = 8'(f(a) ** 0); n = c; end
endmodule
// ==calltask
module t(input [7:0] a, input [7:0] b, output reg [3:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = 0; if ((f(a) & 8'h0f) > 8'h0f) q = 3; n = c; end
endmodule
// ==callcase
module t(input clk, input [7:0] a, input [7:0] b, output reg [3:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) begin q <= b[3:0] | {4{|(f(a) | 8'h1)}}; end
endmodule
