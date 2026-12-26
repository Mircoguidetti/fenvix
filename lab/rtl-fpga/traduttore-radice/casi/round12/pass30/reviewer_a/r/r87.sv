module r87s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r87(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd23; localparam logic [4:0] L = 5'd9;
  wire [4:0] t0 = 5'd18; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r87s u(5'd26, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0[k0 +: 1] < 3'd5) && (~|a[2]));
  always_ff @(posedge clk) begin y0 <= fu((P[k0 +: 7] == b[1]), (t0 == L[k1])); y1 <= fu((t0[k1] != P), (S.f[k0 +: 1] && t1[a[3:0]])); case ((k0 ? a[k0 +: 3] : a[k0 +: 3])) (a[2] || t0[k1]): y2 <= a; (t0[0] >= t1[k0 +: 3]): y2 <= ~a; default: y2 <= (L[6 +: 7] ^ S.f[6 +: 1]); endcase end
endmodule
