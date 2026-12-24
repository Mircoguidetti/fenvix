// M2: il clock si chiama \1clk o \$clk : il traduttore muore
module digclk(input \1clk , input d, output reg q); always @(posedge \1clk ) q <= d; endmodule
module dollclk(input \$clk , input d, output reg q); always @(posedge \$clk ) q <= d; endmodule
