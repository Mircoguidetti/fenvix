virtual class C #(parameter int W = 8); static function logic [W-1:0] g(input logic [W-1:0] b); g[W-1] = b[W-1]; for (int i = W - 2; i >= 0; i--) g[i] = g[i+1] ^ b[i]; endfunction endclass
module x3(input clk, input [7:0] d, output [7:0] o, output e1); localparam logic [7:0] K = C#(8)::g(8'h80); assign o = C#(8)::g(d); assign e1 = K != 8'hff; endmodule
