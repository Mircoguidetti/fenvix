module in15(input clk, input [7:0] d, output logic [7:0] q);
 logic en_n; initial en_n <= 1; always_latch if (!en_n) q = 8'd5;
endmodule
