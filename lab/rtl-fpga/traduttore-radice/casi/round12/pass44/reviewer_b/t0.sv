module t0(input clk, input [1:0] b, input [7:0] d, input we, output logic [7:0] q);
 logic [3:0][7:0] m;
 always_ff @(posedge clk) begin if (we) m[b] <= d; q <= m[~b]; end
endmodule
