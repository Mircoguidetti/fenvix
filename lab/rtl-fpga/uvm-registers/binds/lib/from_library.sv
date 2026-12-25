// a module that only -y finds
module from_library(input clk, input [7:0] x);
  in_library: assert property (@(posedge clk) x != 8'h12);
  seen: cover property (@(posedge clk) x == 8'h12);
endmodule
