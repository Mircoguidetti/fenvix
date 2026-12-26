module r86s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r86(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd17; localparam logic [4:0] L = 5'd29;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r86s u(5'd19, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({a[2], t1[6 +: 1]} == (t1[k1] << b[1:0]));
  always_ff @(posedge clk) begin y0 <= ((t1[6 +: 3] + b) * {P[k0 +: 2], S.f[k0 +: 2]}); if (((b[1] << 2) & (!L[5+1:5]))) y1 <= (a[k0 +: 2] < P); else y1 <= b; y2 <= fu($signed(3'd5), (t1[4 +: 7] & P)); end
endmodule
