module r57s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r57(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd27; localparam logic [4:0] L = 5'd21;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r57s u(5'd5, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (~&(P[k0 +: 1] & t1));
  always_ff @(posedge clk) begin case ((P[k1] + t1[k1])) (P[k0 +: 3] + t1[a[3:0]]): y0 <= a; (P[5+6:5] == a[3+6:3]): y0 <= ~a; default: y0 <= {2{a}}; endcase y1[2] <= ((t0[3+1:3] | t1[4+1:4]) == (P[k0 +: 2] >> b[1:0])); y2 <= ((t1[k0 +: 7] == t1[a[3:0]]) && (b >= a[5+6:5])); end
endmodule
