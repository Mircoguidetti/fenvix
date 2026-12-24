module tdp_ord(input wclk, input aclk, input we_a, input we_b, input [1:0] addr_a, input [1:0] addr_b,
  input [7:0] di_a, input [7:0] di_b, output reg [7:0] do_a);
  reg [7:0] mem [0:3];
  always @(posedge wclk) if (we_a) mem[addr_a] <= di_a;
  always @(posedge aclk) begin if (we_b) mem[addr_b] <= di_b; do_a <= mem[addr_a]; end
endmodule
