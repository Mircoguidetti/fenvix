module r36s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r36(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd142; localparam logic [7:0] L = 8'd87;
  wire [7:0] t0 = 8'd70; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r36s u(8'd29, 4'd8, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((3'd5 + t1) == (t1[8 +: 2] + P[a[3:0]]));
  always_ff @(posedge clk) begin y0 <= (((P[k1] << b[1:0]) < (t1[6+2:6] == t0[9+6:9])) << 2); y1 <= ((a ^ P[k0 +: 7]) << 1); y2[2] <= ((a[k1] < t1[k0 +: 7]) - (a[a[3:0]] | P[k1])); end
endmodule
