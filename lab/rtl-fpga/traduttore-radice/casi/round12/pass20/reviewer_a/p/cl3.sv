virtual class C #(parameter N = 4); static function automatic logic [N-1:0] f(input logic [N-1:0] x); return x + N; endfunction endclass
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = C#(4)::f(a) + C#(8)::f(b); assign e = 4'(a + 4) + 32'(8'(b + 8));
endmodule
