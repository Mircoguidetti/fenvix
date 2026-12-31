module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic x; always_ff @(posedge clk) case ({en,we}) 2'b01: x <= 0; 2'b10: x <= 1; 2'b11: x <= ~x; default: x <= x; endcase assign q = x, r = ~x;
endmodule
