// parameterised classes as type libraries, localparam type, modport expressions, nested struct with arrays of enums, $bits/$left/$size everywhere
class fx #(parameter int I = 8, F = 8); typedef logic signed [I+F-1:0] t; typedef struct packed { logic v; t [1:0] c; } p_t;
  static function automatic t mul(t a, t b); logic signed [2*(I+F)-1:0] x; x = a * b; x = (x + (1 <<< (F - 1))) >>> F; if (x > $signed({1'b0, {(I+F-1){1'b1}}})) return {1'b0, {(I+F-1){1'b1}}}; return t'(x); endfunction
endclass
interface cfgif; logic [31:0] w; logic we; wire [7:0] gg = w[7:0], zz = w[15:8]; wire [15:0] hh = w[31:16]; modport drv (output w, output we); modport snk (input .g(gg), input .z(zz), input .hi(hh), input we); endinterface
module g03_s (input logic clk, cfgif.snk c, input fx#(4, 12)::p_t i, output fx#(4, 12)::p_t o); localparam type T = fx#(4, 12)::t; T g; logic [$left(c.hi):0] k; localparam int H = $size(i.c); always_ff @(posedge clk) begin if (c.we) begin g <= T'({c.z, c.g}); k <= c.hi; end o.v <= i.v; for (int n = 0; n < H; n++) o.c[n] <= fx#(4, 12)::mul(i.c[n], g) ^ T'(k[$bits(k)-1 -: 4]); end endmodule
module g03 (input logic clk, input logic we, input logic [15:0] a, b, input logic [32:0] i, output logic [32:0] o); cfgif c (); assign c.w = {b, a}, c.we = we; fx#(4, 12)::p_t x, y; assign x = i, o = y; g03_s u (.clk, .c(c.snk), .i(x), .o(y)); endmodule
