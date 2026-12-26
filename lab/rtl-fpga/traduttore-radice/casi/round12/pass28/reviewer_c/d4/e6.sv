




module e6(input clk, c, input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); logic [15:0] m; always_ff @(posedge clk) begin if (c) m[7:0] <= 8'(a ** b) + 8'd1; m[15:8] <= a; end assign r = m[7:0]; endmodule




