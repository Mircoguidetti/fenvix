module r15s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r15(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd16; localparam logic [4:0] L = 5'd10;
  wire [4:0] t0 = 5'd11; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r15s u(5'd24, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (!{2{t1}});
  always_ff @(posedge clk) begin y0[3] <= ((L[a[3:0]] && S.f[5 +: 7]) - $signed(P[a[3:0]])); case ((b[1] && t0)) (S.f[k0 +: 7] * P[5+2:5]): y1 <= a; (t1[4 +: 2] - k0): y1 <= ~a; default: y1 <= (1'b1 != S.f[-1+6:-1]); endcase if (((^S.f[6 +: 3]) * (3'd5 ? a[k0 +: 2] : P[-1+6:-1]))) y2 <= (t0[3+0:3] & L[k0 +: 2]); else y2 <= b; end
endmodule
