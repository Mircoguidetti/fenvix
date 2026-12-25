// about: two early reads one after the other, between two memories with an image
// image: first loadable, second loadable
// second: addr.hex addr_b.hex
// early: 2
module chain(input clk, input we, input [2:0] a, input [7:0] d, output [7:0] q);
  reg [7:0] first [0:7]; reg [7:0] second [0:7]; reg [2:0] pc = 3'd4;
  initial begin $readmemh("addr.hex", first); $readmemh("small.hex", second); end
  always @(posedge clk) begin pc <= pc + 3'd3; if (we) second[a] <= d; if (we) first[a] <= {5'd0, d[2:0]}; end
  assign q = second[first[pc][2:0]];
endmodule
