// G pack N=16,12 A=1,3 W=5signed : if (e || i < 4) m[i - A]
module c2_48(input clk, input rst, input signed [4:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 logic [15:0] y [2];
 for (genvar g = 0; g < 2; g++) begin : G localparam N = g ? 16 : 12, A = g ? 1 : 3; logic [N-1:0][3:0] m; logic [15:0] o;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (e || i < 4) m[i - A] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
 assign y[g] = o; end assign q = {y[1], y[0]};
endmodule
