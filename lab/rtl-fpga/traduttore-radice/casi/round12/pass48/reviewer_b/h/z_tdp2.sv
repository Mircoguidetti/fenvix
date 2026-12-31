module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 reg [7:0] m[0:15]; always @(posedge clk) begin if (we) m[a] = d; q <= m[a]; end always @(posedge clk) begin if (en) m[b] = e; r <= m[b]; end
endmodule
