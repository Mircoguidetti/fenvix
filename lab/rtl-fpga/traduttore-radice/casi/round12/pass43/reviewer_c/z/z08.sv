module z08(input clk, we, input [2:0] i, input [3:0] d, output logic [31:0] v, output logic [3:0][3:0] w); always_ff @(posedge clk) if (we) begin v[i*4+4 +: 4] <= d; w[i] <= d; end endmodule
