module t(input clk, input [15:0] v, input [7:0] g, input [15:0] th, output logic s); wire [23:0] p = v * g; always_ff @(posedge clk) s <= p[23:8] >= th; endmodule
