module r63s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r63(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd241; localparam logic [7:0] L = 8'd196;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r63s u(8'd76, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {2{(^S.f[k1])}};
  always_ff @(posedge clk) begin y0 <= ((t1[9 +: 1] >= t1[8 +: 2]) ? (a[2] ? P[8+1:8] : t0[k1]) : (S.f[k0 +: 7] == t1[7 +: 2])); y1[2] <= {2{(a[k0 +: 1] >> b[1:0])}}; y2 <= fu((P[a[3:0]] ^ t1[k0 +: 2]), (t1[6+2:6] * t1[7 +: 2])); end
endmodule
