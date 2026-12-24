module t(input clk, input [7:0] a, b, output logic [63:0] y);
 assign y = (a < b) ? {24'd0, a, 32'hffffffff} : {24'd0, a, 32'd0};
endmodule
