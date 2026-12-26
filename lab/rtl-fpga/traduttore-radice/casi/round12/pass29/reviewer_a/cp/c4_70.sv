// G pack N=6,5 A=1,3 W=4: if (i < N - A) m[i + j]
module c4_70(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 6 : 5, A = g ? 1 : 3; logic [N-1:0][3:0] m; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (i < N - A) m[i + j] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
