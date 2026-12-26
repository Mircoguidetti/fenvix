// one clock with both edges, an asynchronous reset to the first values, a register without reset that reads one with it
module both(input clk, input rst_n, input [7:0] d, output reg [7:0] q, output reg [7:0] s, output reg [7:0] n);
  initial begin q = 0; s = 0; n = 0; end
  always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'd0; else q <= q + d;
  always @(posedge clk) s <= q;
  always @(negedge clk or negedge rst_n) if (!rst_n) n <= 8'd0; else n <= s;
endmodule
