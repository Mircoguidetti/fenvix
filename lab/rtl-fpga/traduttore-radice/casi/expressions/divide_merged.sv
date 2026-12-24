module divide_merged(input [2:0] a, output [2:0] y4, output y7);
  assign y4 = $signed((|a)/(|a));
  assign y7 = (|a)/(|a);
endmodule
