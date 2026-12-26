module r42s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r42(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd5008; localparam logic [12:0] L = 13'd842;
  wire [12:0] t0 = 13'd2897; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r42s u(13'd7583, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[a[3:0]] == 3'd5) == (P[14 +: 1] < P[k0 +: 2]));
  always_ff @(posedge clk) begin y0[2] <= {2{{P, P[a[3:0]]}}}; y1 <= fu((!P[12+6:12]), (L[k0 +: 3] << k1[1:0])); y2 <= fu((t1[12 +: 2] | t0[14+1:14]), (a[13+0:13] - t1)); end
endmodule
