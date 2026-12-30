// two always_comb that share an unpacked array of structs by field, wires of structs, casts between enum and int, partial ports
package vq; typedef enum logic [2:0] {RED = 3'd1, GRN = 3'd3, BLU = 3'd6} col_e; typedef struct packed {logic en; col_e c; logic [7:0] n; union packed {logic [15:0] h; logic [1:0][7:0] b;} u;} s_t; endpackage
module v04 import vq::*; (input logic clk, rst, input logic [3:0][7:0] a, input logic [1:0] w, input logic [2:0] cc, output s_t [3:0] o, output logic [2:0] nx, output logic [31:0] sum, output logic hit);
  s_t t [4], q [4]; logic [7:0] pfx [5];
  always_comb for (int i = 0; i < 4; i++) begin t[i].en = a[i] > 8'd64; t[i].c = i == int'(w) ? col_e'(cc) : q[i].c; end
  always_comb for (int i = 0; i < 4; i++) begin t[i].n = pfx[i+1]; t[i].u.b[1] = a[i] ^ q[i].u.b[0]; t[i].u.b[0] = q[i].u.h[15:8]; end
  assign pfx[0] = 8'h0; for (genvar i = 0; i < 4; i++) assign pfx[i+1] = pfx[i] + a[i];
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (rst) q[i] <= '{en: 0, c: RED, n: 0, u: 16'h0}; else if (t[i].en) q[i] <= t[i]; else q[i].u.h <= {<<4{t[i].u.h}};
  always_comb begin o = {q[3], q[2], q[1], q[0]}; sum = '0; foreach (q[i]) sum += {q[i].u.h, q[i].n, 8'(q[i].c)}; hit = 0; foreach (q[i]) hit |= q[i].c inside {GRN, BLU}; end
  always_comb unique case (q[w].c) RED: nx = GRN; GRN: nx = BLU; BLU: nx = RED; default: nx = 3'd0; endcase
endmodule
