module r50s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r50(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd219; localparam logic [7:0] L = 8'd60;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r50s u(8'd233, 4'd8, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = $signed((P[k0 +: 2] || b));
  always_ff @(posedge clk) begin y0 <= ((t1 >> k1[1:0]) >= (t0[k1] * P[k0 +: 3])); if (((P[a[3:0]] + 1'b1) != (b || P[7+2:7]))) y1 <= (P[9 +: 1] ^ t1[6+6:6]); else y1 <= b; y2 <= fu((t1[a[3:0]] >> k1[1:0]), (t0[a[3:0]] << b[1:0])); end
endmodule
