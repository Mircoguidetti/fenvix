module r13s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r13(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd202; localparam logic [7:0] L = 8'd13;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r13s u(8'd23, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({P[k1], t0[0]} ? {a[7 +: 2], P[8+0:8]} : (k0 < P[k1]));
  always_ff @(posedge clk) begin y0 <= ((t0 < t1[6 +: 2]) == (t1[a[3:0]] || S.f[8+0:8])); case ((P[a[3:0]] & P[8+2:8])) (t1 - t1): y1 <= a; (P[2 +: 7] && a): y1 <= ~a; default: y1 <= (t0 | k1); endcase y2 <= {(L[a[3:0]] >= b[1]), (t0[k1] != P[k1])}; end
endmodule
