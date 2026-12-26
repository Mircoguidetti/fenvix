module r66s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r66(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd25; localparam logic [4:0] L = 5'd8;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r66s u(5'd2, 4'd4, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {2{(a[2] >> 1)}};
  always_ff @(posedge clk) begin y0 <= {(~&(b + P[4 +: 3])), ((~&t1[a[3:0]]) != (a[k0 +: 1] ? k1 : P[a[3:0]]))}; if (((S.f[k0 +: 3] || a[a[3:0]]) != (^3'd5))) y1 <= (t0[0] << k1[1:0]); else y1 <= b; y2 <= (((a[4+1:4] < P[k1]) - (a[k1] != t0[k1])) && {(t0[a[3:0]] | a[4+1:4]), (t1 == P)}); end
endmodule
