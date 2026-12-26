module r99s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r99(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd225; localparam logic [7:0] L = 8'd95;
  wire [7:0] t0 = 8'd64; wire [7:0] t1; wire [3:0] k0 = 4'd0, k1;
  r99s u(8'd149, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[k1] ? a[a[3:0]] : P[k1]) + (t1[a[3:0]] * t0[7+1:7]));
  always_ff @(posedge clk) begin case ((P[6 +: 7] << 2)) (^P): y0 <= a; (t1[7+6:7] & 3'd5): y0 <= ~a; default: y0 <= $signed(t0); endcase case ({t1[7 +: 7], t0[0]}) (t0[k1] != P[a[3:0]]): y1 <= a; (1'b1 || 1'b1): y1 <= ~a; default: y1 <= $signed(P[k0 +: 1]); endcase case ((P[k1] - t0[a[3:0]])) (P - S.f[a[3:0]]): y2 <= a; (a[k1] == S.f[k1]): y2 <= ~a; default: y2 <= (1'b1 ^ t1[6+1:6]); endcase end
endmodule
