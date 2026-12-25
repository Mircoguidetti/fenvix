module tw_partial(input clk, input en, input [7:0] d, output logic [15:0] q = 16'h1234); always_ff @(posedge clk) if (en) q[7:0] <= d; always_ff @(posedge clk) if (en) q[15:8] <= d; endmodule
