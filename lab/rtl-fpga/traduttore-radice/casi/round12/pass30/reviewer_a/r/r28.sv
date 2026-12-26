module r28s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r28(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd23; localparam logic [4:0] L = 5'd29;
  wire [4:0] t0 = 5'd0; wire [4:0] t1; wire [3:0] k0 = 4'd0, k1;
  r28s u(5'd6, 4'd1, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({S.f[k0 +: 1], 3'd5} * (S.f[a[3:0]] && t1[a[3:0]]));
  always_ff @(posedge clk) begin y0 <= ((3'd5 || P[a[3:0]]) & (P[3+6:3] != t1)); y1 <= fu((P[4+1:4] >> b[1:0]), (~|b[1])); y2 <= ((S.f[k1] == P[k0 +: 7]) && (!t1)); end
endmodule
