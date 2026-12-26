module r95s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r95(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4209; localparam logic [12:0] L = 13'd7763;
  wire [12:0] t0 = 13'd2095; wire [12:0] t1; wire [3:0] k0 = 4'd11, k1;
  r95s u(13'd2528, 4'd13, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[12 +: 7] ^ P) >= (P[12+2:12] >= a[k0 +: 3]));
  always_ff @(posedge clk) begin y0 <= ((P[k1] & t1[11 +: 3]) || {2{t0[0]}}); y1 <= fu((~&P[a[3:0]]), (t1[13 +: 2] << b[1:0])); y2 <= $signed((P[11 +: 2] < P[a[3:0]])); end
endmodule
