module r62s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r62(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd5513; localparam logic [12:0] L = 13'd7737;
  wire [12:0] t0 = 13'd2669; wire [12:0] t1; wire [3:0] k0 = 4'd11, k1;
  r62s u(13'd5648, 4'd13, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t0[11 +: 3] ? P[k1] : b[1]) || (a << b[1:0]));
  always_ff @(posedge clk) begin if (((P[k0 +: 2] + L[k0 +: 3]) != {2{a[k1]}})) y0 <= (L[k0 +: 7] << 1); else y0 <= b; y1 <= (!((L[k0 +: 1] * L[k0 +: 2]) & $signed(L[13+6:13]))); y2 <= ((t1[k1] || k0) >> b[1:0]); end
endmodule
