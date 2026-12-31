//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] p [4]; always_ff @(posedge clk) begin p[0] <= a; for (int i = 1; i < 4; i++) p[i] <= p[i-1]; end assign y = p[3]; assign z = '0;
endmodule
