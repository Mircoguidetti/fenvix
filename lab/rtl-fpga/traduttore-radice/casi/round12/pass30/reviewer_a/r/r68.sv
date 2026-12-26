module r68s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r68(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd7916; localparam logic [12:0] L = 13'd6733;
  wire [12:0] t0 = 13'd0; wire [12:0] t1; wire [3:0] k0 = 4'd0, k1;
  r68s u(13'd7056, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((!t0) & (k1 << 1));
  always_ff @(posedge clk) begin if ({2{(a[2] & P[a[3:0]])}}) y0 <= (3'd5 << b[1:0]); else y0 <= b; case ($signed(L[k0 +: 1])) (t0[a[3:0]] | P[14 +: 3]): y1 <= a; (a[11 +: 7] * t0[k0 +: 3]): y1 <= ~a; default: y1 <= (!P[k0 +: 7]); endcase y2 <= ({2{a[2]}} != (P[14 +: 1] ? t0[13+1:13] : 3'd5)); end
endmodule
