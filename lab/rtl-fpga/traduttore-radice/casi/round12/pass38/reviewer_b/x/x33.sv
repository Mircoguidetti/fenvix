
module x33(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] c [2]; logic s; always_ff @(posedge clk) begin s <= ~s; c[s] <= a; if (c[~s] > b) q <= c[~s]; end assign r = s;
endmodule
