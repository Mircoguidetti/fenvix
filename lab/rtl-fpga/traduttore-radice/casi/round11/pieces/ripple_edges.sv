module ripple_edges(input clk, input rst_n, input [3:0] d, output reg [3:0] q, output reg [3:0] c, output reg a, output reg w);
  initial begin a = 0; c = 0; w = 0; q = 0; end
  always @(posedge clk) a = d[0]; always @(posedge clk) q <= {q[2:0], d[1]}; always @(a) c = c + 1;
  always @(posedge a or negedge rst_n) if (!rst_n) w = 0; else w = ~w;
endmodule
