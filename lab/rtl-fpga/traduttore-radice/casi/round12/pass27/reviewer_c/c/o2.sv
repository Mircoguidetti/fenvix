module top(input clk, input [15:0] a, output logic [15:0] y); localparam logic [7:0] TAB = 8'hb5; localparam int LOW = TAB[1 -: 4] >> 2; always_ff @(posedge clk) y <= a + LOW; endmodule
