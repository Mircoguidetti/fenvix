module r83s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r83(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd216; localparam logic [7:0] L = 8'd83;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r83s u(8'd173, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0[9 +: 2] >= b) ^ $signed(t0[0]));
  always_ff @(posedge clk) begin y0 <= (((t1 ? S.f[9+1:9] : S.f[a[3:0]]) >> b[1:0]) & ({2{t0}} << b[1:0])); y1 <= (((P[k1] < a) == (L[7 +: 7] >= t0[0])) << 2); y2 <= fu({2{P}}, (k0 ^ P[k1])); end
endmodule
