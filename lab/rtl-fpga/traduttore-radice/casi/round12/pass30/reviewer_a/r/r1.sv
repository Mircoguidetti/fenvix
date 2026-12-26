module r1s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r1(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd18; localparam logic [4:0] L = 5'd0;
  wire [4:0] t0 = 5'd9; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r1s u(5'd15, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[3+1:3] && S.f[5 +: 3]) | (k0 && P[4 +: 2]));
  always_ff @(posedge clk) begin y0 <= ((L[a[3:0]] >= P[a[3:0]]) ^ {a, b[1]}); y1 <= ((^(!P[a[3:0]])) ? ({a[k1], t0[4+6:4]} * (P[a[3:0]] + t0[0])) : {(t1[k1] || a), (a[2] << b[1:0])}); y2 <= fu((a[2] | a[2]), (P[a[3:0]] ^ a[4 +: 1])); end
endmodule
