module r19s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r19(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4450; localparam logic [12:0] L = 13'd5523;
  wire [12:0] t0 = 13'd3658; wire [12:0] t1; wire [3:0] k0 = 4'd11, k1;
  r19s u(13'd7409, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({2{P[k1]}} << k1[1:0]);
  always_ff @(posedge clk) begin if (((!b[1]) && (t0[12+1:12] >> 1))) y0 <= (L[k0 +: 7] + L[a[3:0]]); else y0 <= b; y1 <= {((~&k1) >> 1), ((P[14 +: 2] >= P[7 +: 7]) ? $signed(b) : (P - t1[k0 +: 2]))}; y2 <= fu((|3'd5), (t1[7 +: 7] || a[2])); end
endmodule
