//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
assign y[3:0] = a[3:0]; always_ff @(posedge clk) y[7:4] <= b[3:0]; assign z = 0;
endmodule
