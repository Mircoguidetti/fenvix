virtual class C #(parameter W=4); static function automatic [W-1:0] g(input [W-1:0] b); return b ^ (b >> 1); endfunction static function int cnt(input [W-1:0] b); cnt = 0; foreach (b[i]) cnt += b[i]; endfunction endclass
module t(input clk, input [7:0] a, output [7:0] o, output [3:0] p, output [31:0] q); assign o = C#(8)::g(a); assign p = C#(4)::g(a[3:0]); assign q = C#(8)::cnt(a); endmodule
