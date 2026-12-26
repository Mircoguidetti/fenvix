module r46s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r46(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd28; localparam logic [4:0] L = 5'd14;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r46s u(5'd22, 4'd5, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P == P[5 +: 3]) << 2);
  always_ff @(posedge clk) begin y0[0] <= ((t1[a[3:0]] * a[k0 +: 7]) << b[1:0]); if (((a[k0 +: 3] * 3'd5) == $signed(1'b1))) y1 <= (t0[k0 +: 7] ^ t1); else y1 <= b; y2 <= (((P[k1] >= a[k1]) * (a[k0 +: 7] && P[5 +: 7])) & ((S.f[k0 +: 1] & P[a[3:0]]) | (3'd5 != a[k1]))); end
endmodule
