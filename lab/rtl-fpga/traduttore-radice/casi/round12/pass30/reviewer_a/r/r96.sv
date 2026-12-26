module r96s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r96(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd208; localparam logic [7:0] L = 8'd231;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r96s u(8'd223, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {2{(a || b)}};
  always_ff @(posedge clk) begin y0 <= fu((P[a[3:0]] & b), (b[1] ? a : a)); y1 <= (((t0[7+6:7] ? L[a[3:0]] : t1) && (a[a[3:0]] == P[k1])) | ((b || t1[k1]) == (P[k0 +: 2] < a[a[3:0]]))); y2 <= ((P[k1] >> b[1:0]) + (t1[2 +: 7] & t0[a[3:0]])); end
endmodule
