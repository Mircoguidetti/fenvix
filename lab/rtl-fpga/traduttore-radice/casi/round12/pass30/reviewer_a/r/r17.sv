module r17s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r17(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd7488; localparam logic [12:0] L = 13'd254;
  wire [12:0] t0 = 13'd5809; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r17s u(13'd5767, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((k1 ? P[k0 +: 1] : L[a[3:0]]) >= (P[k1] >> 2));
  always_ff @(posedge clk) begin if (((t1 | t0[k0 +: 3]) < (P[k0 +: 2] ^ a[13 +: 2]))) y0 <= {2{k0}}; else y0 <= b; y1 <= (((L[k1] != t0[13 +: 1]) == (3'd5 != t0)) >> k1[1:0]); y2 <= fu((a[12 +: 7] - S.f[k0 +: 3]), (k0 << 1)); end
endmodule
