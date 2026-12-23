module b2(input clk, input [3:0] cnt, input [8:1] data, output txd);
  reg [3:0] c = 0; always @(posedge clk) c <= cnt;
  assign txd = data[c];
endmodule
