module x02(input logic clk, input logic [3:0] a, output logic [15:0] y); logic [15:0] t = 16'h1234; always_ff @(posedge clk) begin t[a] ^= 1'b1; t <<= a[1:0]; {t[3:0], t[15:12]} = {t[15:12], t[3:0]}; end assign y = t;
endmodule
