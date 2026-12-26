module r6s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r6(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd6733; localparam logic [12:0] L = 13'd3858;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r6s u(13'd7321, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0 | t1[k0 +: 1]) | (P[12+1:12] >= t0[k1]));
  always_ff @(posedge clk) begin y0 <= ((!P[k1]) ^ (!k1)); case ((a ? b[1] : P[k1])) (3'd5 | a[7 +: 7]): y1 <= a; (a[k1] != P[11 +: 7]): y1 <= ~a; default: y1 <= (P[k0 +: 2] >> 2); endcase y2 <= {2{(a[13 +: 3] ^ t0[k0 +: 3])}}; end
endmodule
