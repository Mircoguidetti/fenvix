module k25 #(parameter N = 3) (input clk, input [N-1:0] en, input [N-1:0][7:0] d, output logic [7:0] q [N]); // instance arrays
r25 u [N-1:0] (.clk(clk), .en(en), .d(d), .q(q)); endmodule module r25(input clk, en, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
