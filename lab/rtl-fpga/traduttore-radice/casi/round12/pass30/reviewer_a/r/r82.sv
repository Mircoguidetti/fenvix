module r82s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r82(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd24; localparam logic [4:0] L = 5'd6;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r82s u(5'd21, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((3'd5 == t1[k0 +: 7]) >= (t1[k0 +: 7] & P[3+2:3]));
  always_ff @(posedge clk) begin if (((t0[a[3:0]] || t1[5 +: 7]) + (P[5 +: 2] >> 2))) y0 <= (P[k0 +: 1] + L[k0 +: 7]); else y0 <= b; y1 <= (((t1[k0 +: 3] - P) ? {L[4 +: 1], L[4+1:4]} : (b ? a : 3'd5)) & (!(P[5 +: 2] >> k1[1:0]))); y2 <= fu((t0[a[3:0]] >> b[1:0]), (k0 == t1[5+6:5])); end
endmodule
