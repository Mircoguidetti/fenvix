//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb begin y = 0; for (int i = 0; i < 8; i++) begin if (!a[i]) continue; if (i > 5) break; y += 8'(i); end z = 0; end
endmodule
