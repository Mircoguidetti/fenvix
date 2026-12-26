module r91s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r91(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd18; localparam logic [4:0] L = 5'd18;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r91s u(5'd23, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (^(P[6+1:6] - P[k1]));
  always_ff @(posedge clk) begin y0 <= fu((P != S.f[k1]), (a[4+2:4] | P[3+6:3])); y1 <= fu((P[k0 +: 1] ? t0[k1] : S.f[a[3:0]]), (~|a[6+1:6])); case ((b[1] | t1)) (a << 2): y2 <= a; (L[k1] == a): y2 <= ~a; default: y2 <= (k1 ^ k1); endcase end
endmodule
