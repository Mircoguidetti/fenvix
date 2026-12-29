module t(input clk, ck2, input [3:0] d, output logic [3:0] y, z); wire [1:0] c = {ck2, clk}; always_ff @(posedge c[0]) y <= d; always_ff @(posedge c[1]) z <= y; endmodule
