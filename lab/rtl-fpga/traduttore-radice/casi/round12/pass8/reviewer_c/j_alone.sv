module t(input clk, input [7:0] d, input [2:0] a, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] m[8]; logic [7:0] last; logic p = 0; always @(posedge clk) begin m[a] = d; p = ~p; end always @(p) y = m[a]; always @(m[2]) last = m[2] ^ m[3]; always @(posedge p) z <= last + m[1]; endmodule
