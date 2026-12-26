module r84s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r84(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6419; localparam logic [12:0] L = 13'd4001;
  wire [12:0] t0 = 13'd1701; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r84s u(13'd12, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((L[12+2:12] != b) * (t0[k1] << 2));
  always_ff @(posedge clk) begin y0[0] <= ((S.f[k0 +: 2] + t1[k1]) ^ (t1[k0 +: 3] << b[1:0])); case ((^S.f[k0 +: 3])) (a[k0 +: 2] | L[a[3:0]]): y1 <= a; (t1[k0 +: 3] | P): y1 <= ~a; default: y1 <= (b[1] >> k1[1:0]); endcase case ((a[2] && L[a[3:0]])) (b & t0[k0 +: 7]): y2 <= a; $signed(L[a[3:0]]): y2 <= ~a; default: y2 <= (S.f[k1] & P[11+6:11]); endcase end
endmodule
