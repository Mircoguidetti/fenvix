module r90s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r90(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd22; localparam logic [4:0] L = 5'd11;
  wire [4:0] t0 = 5'd6; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r90s u(5'd23, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (^(P[a[3:0]] & S.f[k1]));
  always_ff @(posedge clk) begin y0[3] <= ((P[k0 +: 1] != t1[a[3:0]]) | (L[a[3:0]] != L[3 +: 7])); y1 <= ((k1 == a[k0 +: 2]) * (S.f[3 +: 2] && k0)); y2 <= fu((a[k1] || a), (P[5+0:5] ^ L[6 +: 2])); end
endmodule
