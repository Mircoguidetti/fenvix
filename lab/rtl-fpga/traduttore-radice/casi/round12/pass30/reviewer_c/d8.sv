module ff(input clk, input en = 1'b1, output logic [3:0] q); initial q = 5; always @(posedge clk) if (en) q <= q + 1; endmodule
module d8(input clk, input en, output [3:0] q); ff u(.clk, .en, .q); endmodule
