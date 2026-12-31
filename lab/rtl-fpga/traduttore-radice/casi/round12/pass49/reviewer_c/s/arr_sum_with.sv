//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [3:0][7:0] x; assign x = {a, b, a, b}; always_comb begin z = 0; foreach (x[i]) z += x[i]; y = 0; end
endmodule
