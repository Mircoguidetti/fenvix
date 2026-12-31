module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 bit [7:0] x; byte y; shortint z; always_ff @(posedge clk) begin x <= d; y <= x; z <= y; end assign q = z[15:8], r = y;
endmodule
