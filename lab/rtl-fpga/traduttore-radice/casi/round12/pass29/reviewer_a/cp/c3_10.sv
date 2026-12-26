// G vec N=16,4 A=0,4 W=4signed : if (i + A < N) m[4*g + i[1:0]]
module c3_10(input clk, input rst, input signed [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 16 : 4, A = g ? 0 : 4; logic [N-1:0] m; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (i + A < N) m[4*g + i[1:0]] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
