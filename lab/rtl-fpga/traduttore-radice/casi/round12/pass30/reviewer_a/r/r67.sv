module r67s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r67(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd19; localparam logic [4:0] L = 5'd6;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r67s u(5'd30, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ($signed(t1[4+1:4]) + (P[4 +: 1] ? b[1] : t0[5 +: 1]));
  always_ff @(posedge clk) begin y0[0] <= ((S.f[k0 +: 7] && L[k1]) & (P && t0[0])); case ((L[a[3:0]] | t0[6 +: 2])) (k1 == a): y1 <= a; (t0 + t0[0]): y1 <= ~a; default: y1 <= (a[a[3:0]] ^ S.f[a[3:0]]); endcase case ((a[k1] || L[6 +: 1])) {2{S.f[k0 +: 2]}}: y2 <= a; (a[k1] && a[k0 +: 1]): y2 <= ~a; default: y2 <= $signed(3'd5); endcase end
endmodule
