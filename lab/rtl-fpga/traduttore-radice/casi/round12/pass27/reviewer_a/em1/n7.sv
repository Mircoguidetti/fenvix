class c; static function logic [7:0] add(input logic [7:0] a, b); logic cy; cy = 0; for (int i = 0; i < 8; i++) begin add[i] = a[i] ^ b[i] ^ cy; cy = (a[i] & b[i]) | (cy & (a[i] ^ b[i])); end endfunction endclass
module n7(input clk, input [7:0] d, output logic [7:0] y); always_ff @(posedge clk) y <= c::add(y, d); endmodule
