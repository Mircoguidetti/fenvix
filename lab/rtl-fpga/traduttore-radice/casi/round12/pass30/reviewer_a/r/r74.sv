module r74s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r74(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4221; localparam logic [12:0] L = 13'd4219;
  wire [12:0] t0 = 13'd7887; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r74s u(13'd900, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((a | t1) && (P | t1[k0 +: 7]));
  always_ff @(posedge clk) begin y0 <= ((S.f[11+2:11] * P[k1]) | (P[k1] >= a)); y1[3] <= {(a[a[3:0]] ? S.f[k1] : t1[11+1:11]), (a[k0 +: 7] + S.f[k1])}; y2[1] <= $signed((P[a[3:0]] & S.f[k1])); end
endmodule
