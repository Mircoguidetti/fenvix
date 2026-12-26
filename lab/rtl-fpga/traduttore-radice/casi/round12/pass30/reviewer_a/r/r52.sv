module r52s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r52(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd141; localparam logic [7:0] L = 8'd40;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r52s u(8'd11, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (^(a[2] != a[a[3:0]]));
  always_ff @(posedge clk) begin y0 <= (&((P[k0 +: 7] ^ S.f[9 +: 7]) < (P - t0[k1]))); case ((3'd5 >= k0)) (L[9+0:9] && a): y1 <= a; (a[2] >> 2): y1 <= ~a; default: y1 <= (P[7+1:7] >= t1[9+6:9]); endcase y2 <= {{(t1 + a[9+1:9]), $signed(t1[a[3:0]])}, ((&P[9+2:9]) + (a[k1] || t1))}; end
endmodule
