module t(input clk, input [7:0] a, b, output logic [63:0] y);
 assign y = {32'(a), 32'(-32'(a < b))};
endmodule
