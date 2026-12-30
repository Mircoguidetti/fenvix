module k24(input clk, input [3:0][7:0] a, input [1:0] s, output logic [7:0] y, z); // function with ref-like inout, return of a struct
typedef struct packed {logic [7:0] lo, hi;} t; function automatic t srt(input logic [7:0] x, y); return x < y ? t'{lo: x, hi: y} : t'{lo: y, hi: x}; endfunction
function automatic void sw(inout logic [7:0] x, inout logic [7:0] y); logic [7:0] t; t = x; x = y; y = t; endfunction
always_ff @(posedge clk) begin logic [3:0][7:0] v; v = a; if (v[0] > v[1]) sw(v[0], v[1]); if (v[2] > v[3]) sw(v[2], v[3]); y <= srt(v[0], v[2]).lo; z <= srt(v[1], v[3]).hi; end endmodule
