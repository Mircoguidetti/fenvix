virtual class c #(parameter int W = 8); static function automatic logic [W-1:0] bin2gray(input logic [W-1:0] x); bin2gray[W-1] = x[W-1]; for (int i = 0; i < W-1; i++) bin2gray[i] = x[i] ^ x[i+1]; endfunction
static function automatic logic [W-1:0] gray2bin(input logic [W-1:0] x); logic [W-1:0] r; r[W-1] = x[W-1]; for (int i = W-2; i >= 0; i--) r[i] = r[i+1] ^ x[i]; return r; endfunction endclass
module n4(input clk, input [7:0] d, output logic [7:0] y, z); always_ff @(posedge clk) y <= c#(8)::bin2gray(d); assign z = c#(8)::gray2bin(y); endmodule
