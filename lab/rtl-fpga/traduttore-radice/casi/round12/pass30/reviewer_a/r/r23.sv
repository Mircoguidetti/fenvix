module r23s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r23(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd228; localparam logic [7:0] L = 8'd169;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r23s u(8'd249, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = $signed((t0[7 +: 7] << 2));
  always_ff @(posedge clk) begin y0 <= fu((P[9+6:9] ^ P[k1]), (a[7 +: 2] != t0[0])); y1 <= ($signed({t1[k0 +: 2], L[k1]}) == ((P[k0 +: 1] - 3'd5) || {P[k1], t0[0]})); y2 <= fu((a[7+6:7] && 1'b1), (t0 ^ S.f[9 +: 2])); end
endmodule
