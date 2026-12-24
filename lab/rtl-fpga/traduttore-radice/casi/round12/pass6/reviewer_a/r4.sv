package p; function automatic logic [7:0] f(input logic [7:0] k); /*verilator no_inline_task*/ return k + 1; endfunction endpackage
module t(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] x;
 always_ff @(posedge clk) begin x <= p::f(x) + a; y <= p::f(x); end
endmodule
