module r56s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r56(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4190; localparam logic [12:0] L = 13'd8007;
  wire [12:0] t0 = 13'd4537; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r56s u(13'd820, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = $signed((t1[k0 +: 3] | P[k0 +: 3]));
  always_ff @(posedge clk) begin y0 <= {2{((t1 + t0[14 +: 2]) != (P[k1] & t0[14+1:14]))}}; y1 <= (((b != P[12 +: 2]) < (t1[12+6:12] < a[13 +: 1])) << 2); y2 <= $signed((L[k1] << b[1:0])); end
endmodule
