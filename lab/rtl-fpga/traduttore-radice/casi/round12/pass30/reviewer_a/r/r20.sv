module r20s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r20(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd5621; localparam logic [12:0] L = 13'd7779;
  wire [12:0] t0 = 13'd1076; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r20s u(13'd89, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((b[1] && S.f[k1]) && (P[12+2:12] >> b[1:0]));
  always_ff @(posedge clk) begin case ((P[13 +: 1] || a[k0 +: 3])) (P[k1] - a): y0 <= a; (t1[13+1:13] == a[14 +: 1]): y0 <= ~a; default: y0 <= (P[k0 +: 2] != t0[11 +: 7]); endcase y1 <= fu((P[13 +: 2] >= P[a[3:0]]), (t0[0] << 1)); y2[1] <= $signed((a | P[11+1:11])); end
endmodule
