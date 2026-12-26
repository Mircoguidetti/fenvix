module r51s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r51(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd26; localparam logic [4:0] L = 5'd18;
  wire [4:0] t0 = 5'd31; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r51s u(5'd21, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((&P[a[3:0]]) ? (3'd5 ? a[5+6:5] : P[k0 +: 7]) : (P[k1] * t0[3 +: 2]));
  always_ff @(posedge clk) begin y0 <= fu((t0[0] || t0[a[3:0]]), (t1[a[3:0]] << k1[1:0])); y1 <= fu((P[k0 +: 2] && a[k1]), (P[3 +: 1] ? t1[4 +: 3] : t0[0])); y2 <= ((t1[k1] ? L[4 +: 2] : L[k1]) << 1); end
endmodule
