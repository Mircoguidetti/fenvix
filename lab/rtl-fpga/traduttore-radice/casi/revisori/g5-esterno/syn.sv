module q(input clk, input [3:0] d, output reg [3:0] k);
 always @(posedge clk) begin k <= d;
 // synopsys translate_off
 k <= d + 1;
 // synopsys translate_on
 end
endmodule
