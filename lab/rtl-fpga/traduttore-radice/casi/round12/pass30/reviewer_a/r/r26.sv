module r26s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r26(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd7427; localparam logic [12:0] L = 13'd4825;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r26s u(13'd2243, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((a[k1] & t0[k0 +: 1]) < (t1[k0 +: 7] >> b[1:0]));
  always_ff @(posedge clk) begin y0[0] <= ((a & b) - $signed(b[1])); y1[0] <= (!(S.f[k0 +: 2] << b[1:0])); case ((t1[k1] ? a : P[k1])) (k1 >> 1): y2 <= a; (P * a): y2 <= ~a; default: y2 <= (P[13+2:13] + t0); endcase end
endmodule
