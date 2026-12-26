class c #(int W = 8); static function logic [W-1:0] rev(input logic [W-1:0] x); for (int i = 0; i < W; i++) rev[i] = x[W-1-i]; endfunction endclass
module n3(input clk, input [7:0] d, output logic [7:0] y); assign y = c#(8)::rev(d); endmodule
