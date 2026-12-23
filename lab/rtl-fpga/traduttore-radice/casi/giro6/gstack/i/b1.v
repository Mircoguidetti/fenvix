module b1(input clk, input [3:0] cnt, input [8:1] data, output reg txd);
  always @(posedge clk) txd <= data[cnt];
endmodule
