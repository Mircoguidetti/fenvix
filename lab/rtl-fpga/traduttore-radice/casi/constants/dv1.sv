module dv1(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) begin q = d; q /= q; q = q + ($signed(d) / e) + (e / $signed(e)); end
endmodule
