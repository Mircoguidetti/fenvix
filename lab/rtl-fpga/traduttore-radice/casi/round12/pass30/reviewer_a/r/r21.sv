module r21s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r21(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd29; localparam logic [4:0] L = 5'd20;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r21s u(5'd21, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[k0 +: 2] && P[k1]) == (!t1[3 +: 7]));
  always_ff @(posedge clk) begin y0 <= (((t1[5 +: 1] || t1[4 +: 1]) * (|3'd5)) - ((P[a[3:0]] << 2) * (P[k1] ^ t0[k0 +: 7]))); case ((a[k1] && P[k0 +: 3])) {S.f[a[3:0]], a[2]}: y1 <= a; (1'b1 + b[1]): y1 <= ~a; default: y1 <= (!t0[0]); endcase if (({2{t1}} >> b[1:0])) y2 <= (a[k1] ^ P[6+2:6]); else y2 <= b; end
endmodule
