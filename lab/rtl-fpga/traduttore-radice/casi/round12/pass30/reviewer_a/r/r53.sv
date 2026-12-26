module r53s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r53(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6989; localparam logic [12:0] L = 13'd5033;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r53s u(13'd776, 4'd13, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((L[k1] | P[11+1:11]) != {P[a[3:0]], k0});
  always_ff @(posedge clk) begin if (((t1 >> 2) < (S.f[a[3:0]] ^ t0[13+2:13]))) y0 <= (L[11+1:11] - k1); else y0 <= b; if (((P[a[3:0]] ? S.f[a[3:0]] : t0[a[3:0]]) << 2)) y1 <= (a[11+6:11] || t1[13 +: 3]); else y1 <= b; if (({2{P[a[3:0]]}} >= (t0 + 3'd5))) y2 <= (P[k1] * t0); else y2 <= b; end
endmodule
