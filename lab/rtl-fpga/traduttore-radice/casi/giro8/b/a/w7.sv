module w7(input clk, input [7:0] d, input rst, input s, output reg [7:0] c, output reg [7:0] e, output reg [7:0] g);
  always @(posedge clk or posedge rst) if (rst | s) c <= 0; else c <= d;
  always @(posedge clk or posedge rst) if (rst) e <= 8'h55; else if (s) e <= 3; else e <= d;
  always @(posedge clk or posedge rst) begin if (s) g <= d; if (rst) g <= 7; end
endmodule
