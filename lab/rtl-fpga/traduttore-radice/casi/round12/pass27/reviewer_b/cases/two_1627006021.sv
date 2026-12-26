//C clk=2@0 rst_n
interface I1 #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m); modport t(input q, p, output v, d);
  task push(input logic [7:0] x); m[p] = x; p = p + K[1:0]; endtask
  function logic [7:0] look(input logic [1:0] y); look = m[y] ^ {6'd0, p}; endfunction
endinterface
module I1_s(I1.s z, input logic e, output logic [7:0] y);
  always_ff @(posedge z.ck or negedge z.rn) if (!z.rn) begin z.q <= 8'd232; z.p = 0;  end
    else begin if (z.v & e) begin z.m[z.p] = z.d; z.p = z.p + 1; end z.q <= z.d + z.m[z.p]; end
  assign y = z.m[z.d[1:0]];
endmodule
module M3 #(parameter A = 4, D = 16)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [0:D-1]; initial for (int i = 0; i < 16; i++) m[i] = 16'(i * 8671);
  always_ff @(posedge wk) if (we) begin if (|be) m[wa][wd[1:0]*4 +: 4] <= wd[3:0]; end
  
  always_latch if (!rk) rd = m[ra]; assign pk = m[7];
endmodule
module case_1627006021(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [87:0] o, output [0:0] p);
wire [7:0] i1_y [0:1]; I1 #(1) i1[0:1](.ck(clk), .rn(rst_n));
for (genvar g = 0; g < 2; g++) begin : i1_g I1_s m(.z(i1[g]), .e(b[1]), .y(i1_y[g])); assign i1[g].v = en; assign i1[g].d = (en ? b : a) + 8'(g); end
struct packed {logic c; logic r; logic [5:0] x;} k2; assign k2.c = ~clk; assign k2.r = rst_n; assign k2.x = 6'((i1[1].q | a));
wire [15:0] m3, m3_p; M3 m3_i(.wk(clk), .rk(k2.c), .we(f), .re(f), .be({i1_y[0][1], en}), .wa((f ? i1[1].q : i1[1].q)), .ra(i1_y[1]), .wd({(i1_y[0] & a), b}), .rd(m3), .pk(m3_p));
wire [7:0] m3_l = m3[7:0], m3_h = m3[15:8], m3_k = m3_p[7:0] ^ m3_p[15:8];
logic [0:2][7:0] g4_q;
for (genvar g = 0; g < 3; g++) begin : g4 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge k2.c or negedge rst_n) if (!rst_n) g4_q[g] <= 8'(g * 7); else if (en) g4_q[g] <= m3_l + t; end
  else begin : o always_ff @(negedge k2.c) g4_q[g] <= m3_l ^ t; end
  assign t = g4_q[g] >> 1; end
logic [7:0] q5 = 8'd45; always_ff @(negedge k2.c) if (f) q5 <= g4_q[1];
assign o = {i1_y[1], g4[2].t, i1[1].q, m3_h, q5, i1_y[0], g4_q[1], m3_k, g4_q[0], g4_q[2], m3_l}; assign p = {1'b0};
endmodule
