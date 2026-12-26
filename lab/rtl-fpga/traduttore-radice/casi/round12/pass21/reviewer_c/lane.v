module lane(input clk, input [1:0] k, input [7:0] d, output reg [31:0] word);
  task put(input [1:0] k, input [7:0] d, output [31:0] w);
    integer b;
    for (b = 0; b < 8; b = b + 1) w[k*8 + b] = d[b];
  endtask
  always @(posedge clk) put(k, d, word);
endmodule
module lane1(input clk, input [1:0] k, input [7:0] d, output reg [31:0] word);
  task put(input [1:0] k, input [7:0] d, output [31:0] w);
    w[k*8 +: 8] = d;
  endtask
  always @(posedge clk) put(k, d, word);
endmodule
