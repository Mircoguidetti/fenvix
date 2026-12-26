module r76s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r76(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd246; localparam logic [7:0] L = 8'd154;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r76s u(8'd39, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {(t0[9 +: 2] < t1), (~|k0)};
  always_ff @(posedge clk) begin y0[2] <= (~&(t0[a[3:0]] + 1'b1)); y1 <= (((L[k0 +: 1] + a) & (a[k0 +: 2] << 2)) < ((P[k1] & t1[a[3:0]]) & (a == k1))); y2[3] <= ((P[8 +: 3] & a) ? (!a[2]) : {2{t0[0]}}); end
endmodule
