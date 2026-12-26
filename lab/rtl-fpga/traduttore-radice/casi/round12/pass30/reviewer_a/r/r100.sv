module r100s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r100(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd30; localparam logic [4:0] L = 5'd24;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r100s u(5'd5, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0[6+2:6] ^ L[k0 +: 1]) < (!t1[k1]));
  always_ff @(posedge clk) begin y0[1] <= ((b << k1[1:0]) - (1'b1 & b[1])); y1 <= {((P[k0 +: 3] != b) & (P[5 +: 7] != S.f[4 +: 3])), ((L[4+0:4] ? t1[k1] : a[4+6:4]) || (t1[3+2:3] ^ t1[k0 +: 1]))}; y2 <= ($signed((b && t0)) + ({2{t1}} - (&P[5 +: 3]))); end
endmodule
