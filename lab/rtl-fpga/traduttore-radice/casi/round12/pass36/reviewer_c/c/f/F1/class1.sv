package p; virtual class C #(parameter W=8); static function logic [W-1:0] rev(input logic [W-1:0] x); for (int i=0;i<W;i++) rev[i] = x[W-1-i]; endfunction endclass endpackage
module t(input logic [7:0] a, output logic [7:0] y); assign y = p::C#(8)::rev(a); endmodule
