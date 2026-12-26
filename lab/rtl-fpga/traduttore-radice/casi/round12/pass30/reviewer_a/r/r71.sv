module r71s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r71(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd130; localparam logic [7:0] L = 8'd97;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r71s u(8'd93, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (!(P[k0 +: 2] & t1[7 +: 2]));
  always_ff @(posedge clk) begin y0[2] <= ((k1 || b[1]) << k1[1:0]); case ((1'b1 != t0[0])) (^P[k1]): y1 <= a; {2{S.f[k0 +: 1]}}: y1 <= ~a; default: y1 <= (a[k0 +: 7] < a[k0 +: 7]); endcase y2 <= fu((^a), (P[7 +: 1] * t1[k0 +: 1])); end
endmodule
