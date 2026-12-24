module w6(input clk, input [7:0] d, input rst, output reg [7:0] c, output reg [7:0] e);
  always @(posedge clk or negedge rst) if (rst) c <= 0; else c <= d;
  always @(posedge clk or posedge rst) if (!rst) e <= d; else e <= 8'h55;
endmodule
