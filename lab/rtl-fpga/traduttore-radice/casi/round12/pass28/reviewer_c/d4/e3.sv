

module e3(input clk, c, input signed [7:0] a, input signed [3:0] b, input i, output logic [15:0] r); logic [15:0] m[2]; always_ff @(posedge clk) begin if (c) m[i][7:0] <= a ** b; end assign r = m[0]; endmodule







