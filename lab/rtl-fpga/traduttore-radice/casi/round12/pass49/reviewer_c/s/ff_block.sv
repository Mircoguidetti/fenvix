//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] n; always_ff @(posedge clk) begin n = a + b; if (e) n = n ^ y; y <= n; end assign z = '0;
endmodule
