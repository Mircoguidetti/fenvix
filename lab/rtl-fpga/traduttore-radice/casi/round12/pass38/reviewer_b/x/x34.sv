
module x34(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [255:0] bm; always_ff @(posedge clk) if (rst) bm <= '0; else begin bm[a] <= 1; bm[b] <= 0; end assign r = $countones(bm); assign q = bm[a -: 8];
endmodule
