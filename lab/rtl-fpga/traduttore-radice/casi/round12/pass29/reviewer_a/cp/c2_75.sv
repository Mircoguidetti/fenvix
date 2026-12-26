// G arr N=4,16 A=2,0 W=4: if (i >= A && i < N) m[i + 1][1:0]
module c2_75(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 4 : 16, A = g ? 2 : 0; logic [3:0] m [N]; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin for (int k = 0; k < N; k++) m[k] <= 0; end else if (i >= A && i < N) m[i + 1][1:0] <= d; end
 always_comb begin o = 0; for (int k = 0; k < N; k++) o ^= 16'(m[k]) << ((k*3) % 13); end
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
