//C clk=2
package pk; class cc #(parameter int W = 4); typedef logic [W-1:0] t; static function automatic t inc(input t x); return x + 1; endfunction endclass typedef struct packed {logic [3:0] a; logic b;} s_t; function automatic s_t mk(input logic [3:0] x); s_t s; s.a = x; s.b = ^x; return s; endfunction localparam s_t D = '{a: 4'h5, b: 1'b1}; endpackage
module f_cls import pk::*; (input clk, input rst, input [3:0] d, output s_t q, output [3:0] y); always_ff @(posedge clk) if (rst) q <= D; else q <= mk(d ^ q.a); assign y = cc#(4)::inc(d); endmodule
