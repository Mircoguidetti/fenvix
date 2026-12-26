// G arr N=5,10 A=0,0 W=4: if (e || i < 4) m[i % N]
module c2_19(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 5 : 10, A = g ? 0 : 0; logic [3:0] m [N]; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin for (int k = 0; k < N; k++) m[k] <= 0; end else if (e || i < 4) m[i % N] <= d; end
 always_comb begin o = 0; for (int k = 0; k < N; k++) o ^= 16'(m[k]) << ((k*3) % 13); end
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
