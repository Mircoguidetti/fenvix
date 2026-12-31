module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [31:0] m[256]; initial begin for (int i=0;i<256;i++) m[i] = 32'hffffffff; end always_ff @(posedge clk) begin if (we) m[{a,b}] <= {4{d}}; q <= m[e][7:0]; end assign r = 0;
endmodule
