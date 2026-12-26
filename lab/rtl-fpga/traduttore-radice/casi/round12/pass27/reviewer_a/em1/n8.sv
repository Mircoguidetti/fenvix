class c; static function logic [7:0] cnt(input logic [7:0] a); logic [7:0] n; n = 0; foreach (a[i]) n = n + a[i]; return n; endfunction endclass
module n8(input clk, input [7:0] d, output logic [7:0] y); assign y = c::cnt(d); endmodule
