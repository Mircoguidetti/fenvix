package p; typedef struct packed { logic [3:0] f; logic [11:0] m; logic [1:0][7:0] x; } w_t; endpackage
module t import p::*; (input logic clk, we, input logic [2:0] a, input logic o, input logic [7:0] d, output w_t q); w_t m [8]; always_ff @(posedge clk) begin if (we) begin m[a].x[o] <= d; m[a].f <= m[a].f + 1; end q <= m[a]; end endmodule
