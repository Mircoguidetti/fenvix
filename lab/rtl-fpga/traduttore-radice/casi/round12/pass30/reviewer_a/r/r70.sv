module r70s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r70(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd25; localparam logic [4:0] L = 5'd27;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r70s u(5'd21, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0[k0 +: 3] >> k1[1:0]) - (t0[k1] | P[k0 +: 1]));
  always_ff @(posedge clk) begin case ((k0 ^ P[a[3:0]])) (a[2] >= t0): y0 <= a; (S.f[4+2:4] | b): y0 <= ~a; default: y0 <= (S.f[4+0:4] ^ S.f[5 +: 1]); endcase y1 <= fu((a[k1] != P), {a[k0 +: 7], P[6 +: 2]}); y2[3] <= ((t0[4+1:4] + t1[k0 +: 2]) == (~&S.f[k1])); end
endmodule
