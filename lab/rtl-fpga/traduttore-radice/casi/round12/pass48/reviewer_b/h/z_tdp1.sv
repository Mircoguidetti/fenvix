module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[16]; always_ff @(posedge clk) begin if (en) begin if (we) m[a] <= d; q <= m[a]; end end always_ff @(posedge clk) begin if (rst_n) begin m[b] <= e; end r <= m[b]; end
endmodule
