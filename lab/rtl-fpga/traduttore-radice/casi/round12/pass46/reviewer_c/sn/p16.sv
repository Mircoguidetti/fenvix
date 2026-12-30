package p16p; class cfg #(int A = 1); localparam int B = A * 2; typedef struct packed { logic [B-1:0] x; } t; static function automatic t mk(logic [B-1:0] v); mk.x = ~v; endfunction endclass endpackage
module p16(input clk, input [7:0] a, output p16p::cfg#(4)::t y); always_ff @(posedge clk) y <= p16p::cfg#(4)::mk(a); endmodule
