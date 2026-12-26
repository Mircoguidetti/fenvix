// uq5 unique if registers
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) unique if (a[1:0] == 1) g <= 1; else if (a[2:0] == 3'd5) g <= 2; always_ff @(posedge clk) if (a[1:0] == 1) h <= 1; else if (a[2:0] == 5) h <= 2; endmodule
