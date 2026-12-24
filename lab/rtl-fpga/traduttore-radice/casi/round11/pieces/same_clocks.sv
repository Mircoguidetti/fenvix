module same_clocks(input ca, input cb, input [3:0] d, output reg [3:0] a, output reg [3:0] b, output reg [3:0] c);
  always @(posedge ca) a <= d; always @(posedge cb) b <= a; always @(posedge ca) c <= b;
endmodule
