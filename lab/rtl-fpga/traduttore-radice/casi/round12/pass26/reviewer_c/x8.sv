module x8(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] x [4]; always_ff @(posedge clk) begin x <= '{a, x[0], x[1], x[2]}; if (b[0]) x[b[2:1]] <= b; end
assign q = x[3]; assign r = x[b[4:3]]; assign s = x[0] + x[1] + x[2] + x[3];
endmodule
