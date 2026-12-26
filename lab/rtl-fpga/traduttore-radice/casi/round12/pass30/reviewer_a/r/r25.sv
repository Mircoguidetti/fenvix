module r25s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r25(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd196; localparam logic [7:0] L = 8'd169;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r25s u(8'd237, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({a, a[a[3:0]]} & (k1 >> 1));
  always_ff @(posedge clk) begin y0[3] <= ((L[a[3:0]] ? P : L[6 +: 3]) >> b[1:0]); y1 <= (((b ^ a[2]) >= (3'd5 != t0)) & ((a ^ t1[7+1:7]) ^ (t1[k0 +: 1] >= L[k0 +: 3]))); y2 <= ((L[6 +: 7] != L[8+1:8]) && (P[k0 +: 7] >> k1[1:0])); end
endmodule
