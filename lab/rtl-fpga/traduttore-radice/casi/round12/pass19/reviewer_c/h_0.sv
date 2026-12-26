// ==pw0
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= b + f(a) * 0;
endmodule
// ==pw1
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= b + 8'(f(a) ** 0);
endmodule
// ==pw2
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= b + (1 ** f(a));
endmodule
// ==sh1
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= f(a) >>> 8;
endmodule
// ==sh2
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= b | (f(a) << 9);
endmodule
// ==cnd1
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= f(a) != 0 ? b : b;
endmodule
// ==if1
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) begin q <= b; if (f(a) == 3) begin end end
endmodule
// ==if2
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) begin if (f(a) == 3) q <= b; else q <= b; end
endmodule
// ==idx1
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= {b, 24'(f(a))} >> 24;
endmodule
// ==unused
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
logic [7:0] z;
always_ff @(posedge clk) begin z = f(a); q <= b; end
endmodule
// ==voidc
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) begin void'(f(a)); q <= b; end
endmodule
// ==selfx
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= f(a) ^ f(a) ^ b;
endmodule
// ==selfm
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) q <= f(a) - f(a) + b;
endmodule
// ==ltu
module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) begin q <= b; if (f(a) >= 0) q <= 1; end
endmodule
