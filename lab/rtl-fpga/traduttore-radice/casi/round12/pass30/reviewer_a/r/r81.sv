module r81s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r81(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6878; localparam logic [12:0] L = 13'd3922;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r81s u(13'd3024, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((L[13+0:13] || t1[a[3:0]]) ^ {a[a[3:0]], L[k1]});
  always_ff @(posedge clk) begin y0 <= (~&((t1[k0 +: 3] * t0) + $signed(P[k1]))); y1 <= fu((t1[a[3:0]] & k1), (t1[13 +: 1] ? P[k0 +: 1] : t0)); y2 <= ((t1 >= P[14 +: 3]) >= (P[k1] + L[k0 +: 7])); end
endmodule
