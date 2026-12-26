module r93s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r93(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd235; localparam logic [7:0] L = 8'd118;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r93s u(8'd56, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (~&(t0[0] + P[k0 +: 7]));
  always_ff @(posedge clk) begin case ((k1 >= b)) (a[k1] && P[7 +: 7]): y0 <= a; (S.f[k0 +: 2] && t0[0]): y0 <= ~a; default: y0 <= (t1[k0 +: 2] & P[8+0:8]); endcase y1 <= {((P ? P[a[3:0]] : L[a[3:0]]) == (a < k1)), ((P[k0 +: 2] | t1[k0 +: 2]) >> b[1:0])}; y2 <= (!((L[k0 +: 1] >= L[k1]) >> k1[1:0])); end
endmodule
