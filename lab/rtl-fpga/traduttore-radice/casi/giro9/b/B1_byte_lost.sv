// true dual port RAM, two clocks, byte enables
module tdp_be(input clk_a, input clk_b, input [1:0] we_a, input [1:0] we_b, input [1:0] addr_a, input [1:0] addr_b,
  input [15:0] di_a, input [15:0] di_b, output reg [15:0] do_a, output reg [15:0] do_b);
  reg [15:0] mem [0:3];
  always @(posedge clk_a) begin
    if (we_a[0]) mem[addr_a][7:0] <= di_a[7:0];
    if (we_a[1]) mem[addr_a][15:8] <= di_a[15:8];
    do_a <= mem[addr_a];
  end
  always @(posedge clk_b) begin
    if (we_b[0]) mem[addr_b][7:0] <= di_b[7:0];
    if (we_b[1]) mem[addr_b][15:8] <= di_b[15:8];
    do_b <= mem[addr_b];
  end
endmodule
