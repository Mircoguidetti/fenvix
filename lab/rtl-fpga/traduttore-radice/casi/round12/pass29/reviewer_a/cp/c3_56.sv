// G vec2 N=6,8 A=0,4 W=5: if (i != 7) m[i + 1 +: 2]
module c3_56(input clk, input rst, input [4:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 6 : 8, A = g ? 0 : 4; logic [N+1:0] m; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (i != 7) m[i + 1 +: 2] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
