class C #(int W=4); static function logic [W-1:0] rot(logic [W-1:0] x, int n); return (x << n) | (x >> (W-n)); endfunction endclass
module t(input clk, input [7:0] a, input [2:0] n, output logic [7:0] y); let mx(p,q) = p > q ? p : q; always_ff @(posedge clk) y <= mx(C#(8)::rot(a, int'(n)), a); endmodule
