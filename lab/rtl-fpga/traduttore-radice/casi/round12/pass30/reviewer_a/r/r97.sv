module r97s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r97(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd29; localparam logic [4:0] L = 5'd2;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r97s u(5'd2, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0 - P[3 +: 3]) * (b[1] << b[1:0]));
  always_ff @(posedge clk) begin case ((3'd5 + t0[6 +: 7])) (t0[0] - S.f[k1]): y0 <= a; (a[2] || t0[k0 +: 7]): y0 <= ~a; default: y0 <= (P[k0 +: 3] == P[3+1:3]); endcase y1 <= fu((a[a[3:0]] != P), (3'd5 * t1)); y2[2] <= {2{(P[5 +: 1] * a[6+6:6])}}; end
endmodule
