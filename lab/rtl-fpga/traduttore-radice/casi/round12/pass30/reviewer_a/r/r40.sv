module r40s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r40(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd148; localparam logic [7:0] L = 8'd167;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r40s u(8'd67, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((b[1] ^ a) < (L[a[3:0]] || k0));
  always_ff @(posedge clk) begin y0 <= (((t0[0] && L[k0 +: 1]) & (t0 < P[a[3:0]])) * ({2{L[2 +: 7]}} == (t1 == a[2]))); y1 <= fu((P[8+6:8] | P), (b[1] == L[8 +: 7])); y2 <= ((L[a[3:0]] == a[2]) + (a[6 +: 7] != P)); end
endmodule
