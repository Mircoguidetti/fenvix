module r30s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r30(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6619; localparam logic [12:0] L = 13'd6440;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r30s u(13'd5598, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({t1[13+6:13], t1[7 +: 7]} | {S.f[a[3:0]], S.f[a[3:0]]});
  always_ff @(posedge clk) begin y0 <= (((P[k0 +: 2] ^ t0[k1]) || (b[1] | P[k0 +: 3])) >> 1); case ((!k0)) (b + P[a[3:0]]): y1 <= a; (~|P[11 +: 1]): y1 <= ~a; default: y1 <= $signed(a); endcase if (((L[12+1:12] != t0[k0 +: 2]) + (a[2] || t1[k1]))) y2 <= {2{b}}; else y2 <= b; end
endmodule
