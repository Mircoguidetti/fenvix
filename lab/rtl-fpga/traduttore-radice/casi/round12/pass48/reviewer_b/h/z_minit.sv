module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[16]; initial for (int i=0;i<16;i++) m[i] = i*3; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[b]; end assign r = m[0];
endmodule
