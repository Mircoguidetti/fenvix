module r33s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r33(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd5466; localparam logic [12:0] L = 13'd2123;
  wire [12:0] t0 = 13'd3677; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r33s u(13'd2664, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = $signed((t0 * P[11+2:11]));
  always_ff @(posedge clk) begin y0 <= (((a[11 +: 3] | k1) < (k1 | t0[13 +: 3])) || ((k0 && P) >> k1[1:0])); if (((!t0[k1]) + (k1 & a[a[3:0]]))) y1 <= (S.f[13+0:13] >= a[a[3:0]]); else y1 <= b; y2 <= {(1'b1 < P), (~|P)}; end
endmodule
