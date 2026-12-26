module r24s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r24(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd7232; localparam logic [12:0] L = 13'd6712;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r24s u(13'd4720, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[k0 +: 2] >= P[k1]) - {2{P[k0 +: 3]}});
  always_ff @(posedge clk) begin y0 <= (((~|1'b1) + (t0[a[3:0]] | k0)) ? (!(k0 ^ t0)) : ((t0[12+2:12] ? a[13 +: 1] : t1[k0 +: 2]) * (3'd5 >= P[a[3:0]]))); case ({2{a[k0 +: 3]}}) (!k0): y1 <= a; (a[k0 +: 3] + S.f[13 +: 7]): y1 <= ~a; default: y1 <= (L[a[3:0]] ^ t0[11 +: 7]); endcase y2 <= ((t1 || k1) & (1'b1 | b)); end
endmodule
