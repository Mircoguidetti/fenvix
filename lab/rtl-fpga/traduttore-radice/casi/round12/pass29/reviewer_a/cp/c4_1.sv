// G arr N=6,4 A=0,1 W=4: if (i < N) m[N - 1 - i]
module c4_1(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 6 : 4, A = g ? 0 : 1; logic [3:0] m [N]; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin for (int k = 0; k < N; k++) m[k] <= 0; end else if (i < N) m[N - 1 - i] <= d; end
 always_comb begin o = 0; for (int k = 0; k < N; k++) o ^= 16'(m[k]) << ((k*3) % 13); end
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
