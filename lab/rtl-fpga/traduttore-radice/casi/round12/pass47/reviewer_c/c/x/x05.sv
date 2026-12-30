// unpacked struct config (documented stop?), packed arrays of enum, nested struct literal, wildcard equality, casts to struct, replicated struct
package xp; typedef enum logic [1:0] {A, B, C} e_t; typedef struct packed {e_t [1:0] k; logic [3:0] v;} in_t; typedef struct packed {in_t [1:0] a; logic l;} out_t; localparam out_t Z = '{a: '{default: '{k: '{A, B}, v: 4'h3}}, l: 1'b1}; endpackage
module x05 import xp::*; (input logic clk, rst, input logic [7:0] x, output out_t o, output logic m, output logic [2:0] n, output e_t e);
  out_t [2:0] q; always_ff @(posedge clk) if (rst) q <= {3{Z}}; else begin q[0] <= '{a: {in_t'(x), q[2].a[0]}, l: ^x}; q[2:1] <= q[1:0]; end
  assign o = q[2]; assign m = x ==? 8'b1??0_1?01; assign n = 3'($bits(out_t)) + 3'($size(q)); assign e = q[1].a[x[0]].k[x[1]];
endmodule
