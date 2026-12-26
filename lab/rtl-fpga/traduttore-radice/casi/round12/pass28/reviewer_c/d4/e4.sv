


module e4(input clk, c, input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); logic [15:0] m; always_ff @(posedge clk) begin if (c) m[7:0] <= a ** b; m[15:8] <= a; end assign r = m[7:0] + 1; endmodule






