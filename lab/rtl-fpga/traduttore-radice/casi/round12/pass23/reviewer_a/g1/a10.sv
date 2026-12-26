//# a10
module c #(parameter W = 8)(input [W-1:0] a, output [W-1:0] o); localparam HALF = W / 2, REM = W - HALF; generate if (W == 1) assign o = ~a; else begin wire [HALF-1:0] x; wire [REM-1:0] y; c #(HALF) l(a[HALF-1:0], x); c #(REM) h(a[W-1:HALF], y); assign o = {x, y}; end endgenerate endmodule
module t(input clk, input [12:0] a, output [12:0] o); c #(13) u(a, o); endmodule
