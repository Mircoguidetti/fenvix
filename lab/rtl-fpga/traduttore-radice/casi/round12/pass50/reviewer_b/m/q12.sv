package p; class c #(int W = 8); typedef logic [W-1:0] t; static function automatic t rev(t x); for (int i = 0; i < W; i++) rev[i] = x[W-1-i]; endfunction endclass endpackage
module q12(input logic [11:0] a, output logic [11:0] y); assign y = p::c#(12)::rev(a); endmodule
