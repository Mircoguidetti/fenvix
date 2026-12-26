module r92s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r92(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd132; localparam logic [7:0] L = 8'd214;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r92s u(8'd243, 4'd2, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[a[3:0]] && P[a[3:0]]) < (|S.f[8+6:8]));
  always_ff @(posedge clk) begin y0 <= {2{(a[2] || S.f[k1])}}; y1 <= ((a[a[3:0]] * S.f[a[3:0]]) || (S.f[7+1:7] + t1[2 +: 7])); y2 <= ((~|(t0[6+2:6] << 1)) == ((t1 && t1) << k1[1:0])); end
endmodule
