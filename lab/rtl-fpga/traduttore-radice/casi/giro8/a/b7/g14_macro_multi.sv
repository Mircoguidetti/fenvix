`define SEL(v, k) v[(k) + 1]
`define ADD(a, b) \
   ((a) + \
    (b))
module g14_macro_multi(input clk, input signed [3:0] i, input [15:0] v, output reg [7:0] q);
always @(posedge clk) q <= `ADD(`SEL(v, i), `ADD(i, `SEL(v, i - 4'd2))) + `SEL(v, 3);
endmodule
