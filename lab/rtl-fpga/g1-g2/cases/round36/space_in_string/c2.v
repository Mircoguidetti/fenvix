module c2(input wire clk, output reg [15:0] q);
  wire [15:0] k;
  tag u(.k(k));
  initial q = 0;
  always @(posedge clk) q <= k;
endmodule
module tag(output wire [15:0] k);
  localparam [15:0] T = "A ";
  assign k = T;
endmodule
