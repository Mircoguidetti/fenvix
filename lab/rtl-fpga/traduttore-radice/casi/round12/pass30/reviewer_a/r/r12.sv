module r12s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r12(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd196; localparam logic [7:0] L = 8'd203;
  wire [7:0] t0 = 8'd109; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r12s u(8'd192, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[9 +: 1] >> 1) & (P[k1] + 1'b1));
  always_ff @(posedge clk) begin y0 <= ((L[a[3:0]] >> b[1:0]) && (~&t0[8+0:8])); if (((a + t0[9+2:9]) + (L[k1] < a[2]))) y1 <= (L[2 +: 7] >= S.f[k1]); else y1 <= b; y2 <= fu((t0[a[3:0]] & t1[k1]), (k0 + P[8 +: 7])); end
endmodule
