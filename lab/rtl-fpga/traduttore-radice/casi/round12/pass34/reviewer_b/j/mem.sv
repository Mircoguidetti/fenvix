module t(input logic clk, we, input logic [15:0] a, b, input logic [15:0] d, output logic [15:0] q, r);
 logic [15:0] m [0:99]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end assign r = m[b];
endmodule
