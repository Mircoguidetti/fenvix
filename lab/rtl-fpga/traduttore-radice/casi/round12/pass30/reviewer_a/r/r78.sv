module r78s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r78(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd19; localparam logic [4:0] L = 5'd10;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd3, k1;
  r78s u(5'd8, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((a[k1] == L[3+0:3]) + (P | S.f[a[3:0]]));
  always_ff @(posedge clk) begin y0 <= fu((a[3+6:3] >> k1[1:0]), (t0[k1] >> 2)); if ($signed((t0[k0 +: 7] != L[5 +: 1]))) y1 <= {2{t0[5+2:5]}}; else y1 <= b; y2 <= ((t0[k0 +: 1] ^ L[a[3:0]]) & (S.f[5+0:5] != a[2])); end
endmodule
