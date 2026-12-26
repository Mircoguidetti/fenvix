interface ib(input clk); logic [7:0] d; let dbl = d * 2; endinterface
module le7(input clk, input [7:0] a, output logic [7:0] q); ib i(clk); assign i.d = a; class c #(int W = 4); static function logic [7:0] g(logic [7:0] x); return x + W; endfunction endclass let sum(x) = c#(3)::g(x); always_ff @(posedge clk) q <= sum(i.d); endmodule
