
module dyn_part_fn (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic logic [15:0] ins(input logic [15:0] x, input logic [3:0] v4, input logic [1:0] k); ins = x; ins[k*4 +: 4] = v4; endfunction always_ff @(posedge clk) y <= ins(ins(y, d[3:0], a[1:0]), e[3:0], b[1:0]);
endmodule
