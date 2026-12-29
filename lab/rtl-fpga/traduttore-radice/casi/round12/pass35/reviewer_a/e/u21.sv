package p; typedef struct packed {logic [2:0] a; logic [4:0] b;} s; function automatic s mk(logic [7:0] x); mk.a=x[2:0]; mk.b=x[7:3]; endfunction endpackage
module t import p::*; (input clk, input [7:0] a, output s y [2]); always_ff @(posedge clk) begin y[0]<=mk(a); y[1]<='{a:y[0].a+1,b:y[0].b}; end endmodule
