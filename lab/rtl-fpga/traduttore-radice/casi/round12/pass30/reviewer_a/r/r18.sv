module r18s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r18(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd19; localparam logic [4:0] L = 5'd16;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd3, k1;
  r18s u(5'd1, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {(t0[k0 +: 3] ^ t1), {t0[-1+6:-1], t0[0]}};
  always_ff @(posedge clk) begin y0[0] <= ((L[a[3:0]] ^ P[k0 +: 3]) & (a[a[3:0]] & t0[0])); y1[1] <= ((t1[k1] ^ a[k1]) + (1'b1 & P[a[3:0]])); y2 <= (^(a[2] ? P[4+1:4] : S.f[a[3:0]])); end
endmodule
