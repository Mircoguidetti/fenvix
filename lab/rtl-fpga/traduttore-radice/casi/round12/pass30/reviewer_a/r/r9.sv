module r9s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r9(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd156; localparam logic [7:0] L = 8'd18;
  wire [7:0] t0 = 8'd0; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r9s u(8'd10, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[a[3:0]] * P) & (t0[0] << 2));
  always_ff @(posedge clk) begin y0 <= ((P[k1] >= t0[k1]) >> 1); y1 <= ((L[k0 +: 7] - t1) && {2{b}}); y2 <= ((|(P[7 +: 1] != t1[8 +: 1])) < ((~&a[6 +: 1]) + (1'b1 >= P[k1]))); end
endmodule
