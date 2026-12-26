module r3s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r3(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd18; localparam logic [4:0] L = 5'd18;
  wire [4:0] t0 = 5'd3; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r3s u(5'd26, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((S.f[k0 +: 1] | k0) * (S.f[k1] ^ b));
  always_ff @(posedge clk) begin if ({2{(a[2] >> k1[1:0])}}) y0 <= {2{a[k1]}}; else y0 <= b; case ((t1[a[3:0]] ^ P[k1])) (S.f[k0 +: 2] != b): y1 <= a; $signed(t0[k0 +: 2]): y1 <= ~a; default: y1 <= (L[k0 +: 3] && t0[a[3:0]]); endcase y2 <= ($signed(a[k1]) - (!a[3 +: 2])); end
endmodule
