module t(input clk, input [15:0] a, b, input [2:0] op, output logic [15:0] y, output logic [4:0] e, output logic [2:0] fl);
// bfloat16 multiply and add, with leading zeros and shifts by a variable amount
typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t; bf_t x, z, r; logic [15:0] p; logic [8:0] ex; logic [11:0] ma, mb, su; logic [3:0] lz; logic sw; logic [7:0] df;
function automatic logic [3:0] clz(input logic [11:0] v); clz = 12; for (int i = 11; i >= 0; i--) if (v[i]) begin clz = 4'(11 - i); break; end endfunction
assign x = a, z = b;
always_comb begin r = '0; fl = 0; p = {1'b1, x.m} * {1'b1, z.m}; ex = 9'(x.e) + 9'(z.e) - 9'd127; sw = {z.e, z.m} > {x.e, x.m}; df = sw ? z.e - x.e : x.e - z.e; ma = {1'b0, 1'b1, sw ? z.m : x.m, 3'b0}; mb = {1'b0, 1'b1, sw ? x.m : z.m, 3'b0} >> df; su = (x.s ^ z.s) ? ma - mb : ma + mb; lz = clz(su);
unique case (op) 0: r = '{s: x.s ^ z.s, e: 8'(ex + 9'(p[15])), m: p[15] ? p[14:8] : p[13:7]}; 1: begin r.s = sw ? z.s : x.s; r.m = 7'((su << lz) >> 4); r.e = (sw ? z.e : x.e) + 1 - 8'(lz); end 2, 3: r = op[0] ? (sw ? b : a) : (sw ? a : b); default: fl = {x == z, x.e == '1, !(|a[14:0])}; endcase end
always_ff @(posedge clk) begin y <= r; e <= $clog2(a) + $countones(b[3:0]); end
endmodule
