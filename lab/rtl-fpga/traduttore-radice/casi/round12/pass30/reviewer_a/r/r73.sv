module r73s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r73(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd159; localparam logic [7:0] L = 8'd229;
  wire [7:0] t0 = 8'd206; wire [7:0] t1; wire [3:0] k0 = 4'd0, k1;
  r73s u(8'd130, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = $signed((a[a[3:0]] >> b[1:0]));
  always_ff @(posedge clk) begin y0 <= fu((t1[8 +: 2] || P[8+0:8]), (P[2+6:2] & P[7+1:7])); y1 <= (!((L[9+6:9] & a[6 +: 3]) >> b[1:0])); case ((P[6+2:6] * a)) (L[k1] == t1[8 +: 3]): y2 <= a; (t0[a[3:0]] & S.f[7 +: 2]): y2 <= ~a; default: y2 <= (t0[k1] * t0[0]); endcase end
endmodule
