//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_ff @(posedge clk) begin automatic logic [8:0] t = a + b; y <= t[8:1]; z <= t; end
endmodule
