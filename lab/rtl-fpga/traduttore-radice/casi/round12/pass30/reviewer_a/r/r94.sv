module r94s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r94(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd5591; localparam logic [12:0] L = 13'd775;
  wire [12:0] t0 = 13'd6250; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r94s u(13'd4196, 4'd13, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1 >= P[a[3:0]]) == (t1[k0 +: 1] != t0[k0 +: 2]));
  always_ff @(posedge clk) begin y0 <= (|((t1[k0 +: 3] & S.f[k0 +: 3]) >= (a - t1[a[3:0]]))); y1[1] <= ((!L[11 +: 3]) || (t1[a[3:0]] | L[k0 +: 7])); y2 <= ((!(P[13 +: 7] != t0[k0 +: 2])) || ((t0[k1] ^ S.f[k0 +: 2]) - {P[11 +: 3], L[13 +: 1]})); end
endmodule
