module r77s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r77(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd211; localparam logic [7:0] L = 8'd169;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r77s u(8'd212, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[8+0:8] >> b[1:0]) >= (~|P[a[3:0]]));
  always_ff @(posedge clk) begin if ({2{$signed(t1)}}) y0 <= (b[1] < t1[9 +: 2]); else y0 <= b; y1 <= fu((1'b1 != k0), (t1[k1] * k1)); y2 <= fu((k1 != t1), {2{a}}); end
endmodule
