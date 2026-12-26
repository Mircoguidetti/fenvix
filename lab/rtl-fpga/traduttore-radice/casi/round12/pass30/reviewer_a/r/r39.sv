module r39s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r39(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd24; localparam logic [4:0] L = 5'd6;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r39s u(5'd31, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1 << b[1:0]) || (t0[3+2:3] * a[4 +: 1]));
  always_ff @(posedge clk) begin y0[1] <= ((b & b[1]) < (k0 * t1)); y1 <= fu((S.f[a[3:0]] >= S.f[a[3:0]]), (|t0[4+6:4])); y2 <= ((t0[k0 +: 1] || t0[k1]) && (S.f[4+0:4] >> b[1:0])); end
endmodule
