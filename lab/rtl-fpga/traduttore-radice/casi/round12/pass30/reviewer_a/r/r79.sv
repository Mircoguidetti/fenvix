module r79s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r79(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd30; localparam logic [4:0] L = 5'd7;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r79s u(5'd24, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((a[6 +: 2] & P) - (t0[a[3:0]] >> k1[1:0]));
  always_ff @(posedge clk) begin y0 <= (((t1[5+6:5] != L[3 +: 3]) + (a[k0 +: 7] << k1[1:0])) >> 1); y1 <= (((t1[4 +: 2] & P) >= $signed(k1)) * ((b[1] & b[1]) || (L[a[3:0]] || b[1]))); y2[2] <= {2{(t1[k1] ^ P[6 +: 2])}}; end
endmodule
