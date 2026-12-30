module k04(input clk, input [31:0] a, output logic [31:0] y); // recursion by function automatic
function automatic logic [5:0] pc(input logic [31:0] v, input int w); if (w == 1) return 6'(v[0]); return pc(v, w/2) + pc(v >> (w/2), w/2); endfunction always_ff @(posedge clk) y <= pc(a, 32); endmodule
