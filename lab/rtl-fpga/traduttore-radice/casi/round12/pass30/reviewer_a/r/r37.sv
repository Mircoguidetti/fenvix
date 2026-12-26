module r37s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r37(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd4978; localparam logic [12:0] L = 13'd7792;
  wire [12:0] t0 = 13'd7341; wire [12:0] t1; wire [3:0] k0 = 4'd11, k1;
  r37s u(13'd528, 4'd12, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((b[1] || t0[0]) << 1);
  always_ff @(posedge clk) begin if (((t1[k0 +: 2] >> b[1:0]) && (S.f[12+0:12] && 3'd5))) y0 <= (t1 ? 1'b1 : t0[k0 +: 1]); else y0 <= b; y1 <= ((a[11+0:11] != b[1]) ^ {2{b[1]}}); case ((t0[a[3:0]] && t1[a[3:0]])) (L[k0 +: 7] ^ P[11+6:11]): y2 <= a; {b[1], 3'd5}: y2 <= ~a; default: y2 <= (P[7 +: 7] & S.f[k0 +: 1]); endcase end
endmodule
