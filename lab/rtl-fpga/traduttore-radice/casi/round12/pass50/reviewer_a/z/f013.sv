module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb begin int i; i = 0; y = 0; do begin y += a >> i; i++; end while (i < 4); end
endmodule
