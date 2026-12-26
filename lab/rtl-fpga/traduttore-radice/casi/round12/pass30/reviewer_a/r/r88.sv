module r88s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r88(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd249; localparam logic [7:0] L = 8'd132;
  wire [7:0] t0 = 8'd61; wire [7:0] t1; wire [3:0] k0 = 4'd0, k1;
  r88s u(8'd76, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1 != S.f[k0 +: 3]) == (S.f[k1] + t1[k0 +: 2]));
  always_ff @(posedge clk) begin case ({2{t0[k0 +: 7]}}) (P ? a[2] : L[k0 +: 7]): y0 <= a; {L[7 +: 3], P[8 +: 7]}: y0 <= ~a; default: y0 <= (t1[6 +: 3] || t0[6 +: 2]); endcase y1 <= (({2{3'd5}} << k1[1:0]) && ((a[k0 +: 3] - L[k1]) < (P * a[8+1:8]))); y2 <= (!((a[k0 +: 3] + t0[7+1:7]) < (k1 * k1))); end
endmodule
