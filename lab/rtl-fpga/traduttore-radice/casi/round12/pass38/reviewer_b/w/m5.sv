module m5(input clk, input [127:0] a, input [6:0] n, input signed [99:0] s, t, output logic [127:0] q, output logic l);
always_ff @(posedge clk) begin q <= (a >> n) | (a << (8'd128 - n)); l <= s < t; end
endmodule
