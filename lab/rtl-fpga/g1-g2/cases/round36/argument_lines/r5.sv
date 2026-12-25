`define PICK(s, a, b) ((s) ? (a) : (b))
module r5(input clk, input d, input e, output reg q);
 always @(posedge clk) q <= `PICK(e, d, // when enabled
       q);
endmodule
