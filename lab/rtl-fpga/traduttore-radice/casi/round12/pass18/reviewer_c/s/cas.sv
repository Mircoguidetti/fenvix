module t(input clk, input [31:0] a, output logic hit); initial hit = 1; always @* case (a) 32'h1234_5678: hit = 1; default: hit = 0; endcase endmodule
