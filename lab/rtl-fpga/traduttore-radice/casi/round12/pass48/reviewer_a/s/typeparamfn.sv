class C #(int W = 8); static function automatic logic [31:0] f(logic [31:0] x); return x[W-1:0]; endfunction endclass
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
assign y = C#(16)::f(a);
endmodule
