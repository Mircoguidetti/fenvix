module r54s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r54(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd30; localparam logic [4:0] L = 5'd1;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r54s u(5'd14, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[5 +: 1] >> 1) | (t0[4+1:4] ? t0[k0 +: 3] : a));
  always_ff @(posedge clk) begin case ((P[k1] ? P[k0 +: 7] : k0)) (S.f[k1] * L[a[3:0]]): y0 <= a; (a[a[3:0]] & a[2]): y0 <= ~a; default: y0 <= (t0[k0 +: 3] | 1'b1); endcase case ((&k0)) (P[k1] * a[5+6:5]): y1 <= a; {2{t0[0]}}: y1 <= ~a; default: y1 <= {S.f[k0 +: 2], L[a[3:0]]}; endcase if ((!{2{a[a[3:0]]}})) y2 <= (P[k1] != k1); else y2 <= b; end
endmodule
