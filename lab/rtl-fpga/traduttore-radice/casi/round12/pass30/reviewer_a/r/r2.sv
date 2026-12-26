module r2s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r2(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd18; localparam logic [4:0] L = 5'd19;
  wire [4:0] t0 = 5'd21; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r2s u(5'd8, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (|(P[-1 +: 7] ^ b[1]));
  always_ff @(posedge clk) begin y0 <= ((t1[k1] >> 2) ^ $signed(t0[a[3:0]])); case ((L[3 +: 7] & 3'd5)) (P[4+0:4] ^ P[k1]): y1 <= a; (~|t0[3+6:3]): y1 <= ~a; default: y1 <= {t0[k1], L[a[3:0]]}; endcase y2 <= ((P[k0 +: 1] >= P) | (b != t0[a[3:0]])); end
endmodule
