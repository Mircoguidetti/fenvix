module sub(input [3:0] b, output reg [3:0] z);


  always @(b) z = b + 1;
endmodule
