module t(input clk, sclk, input sm, input [3:0] d, output logic [3:0] y, z); wire c = sm ? sclk : clk; always_ff @(posedge c) y <= d + z; always_ff @(negedge c) z <= y; endmodule
