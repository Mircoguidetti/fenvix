module r49s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r49(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd27; localparam logic [4:0] L = 5'd15;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd3, k1;
  r49s u(5'd8, 4'd5, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ($signed(k1) + (S.f[a[3:0]] || L[5+6:5]));
  always_ff @(posedge clk) begin y0 <= {(S.f[k0 +: 1] | L[k1]), (k0 < k1)}; y1[3] <= ((t1 - t0[4+2:4]) < (b * P[a[3:0]])); if (((a[4+1:4] >> 2) && (a[-1+6:-1] >= t1[k0 +: 1]))) y2 <= (P[a[3:0]] != k0); else y2 <= b; end
endmodule
