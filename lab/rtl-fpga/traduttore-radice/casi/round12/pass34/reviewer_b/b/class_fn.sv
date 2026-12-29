class M #(int W=8, type T=logic signed [W-1:0]); static function T mx(T a, T b); return a>b?a:b; endfunction static function automatic logic [W-1:0] rev(logic [W-1:0] x); for (int i=0;i<W;i++) rev[i]=x[W-1-i]; endfunction endclass
module t(input logic clk, input logic [7:0] a,b, output logic [7:0] y, output logic [4:0] r, output logic [11:0] z);
 always_ff @(posedge clk) begin y <= M#(8)::mx(a,b); r <= M#(5)::rev(a[4:0]); z <= M#(12)::mx({a,4'h0},{b,4'hf}); end
endmodule
