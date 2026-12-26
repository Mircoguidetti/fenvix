// s11 divided clock blocking
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic d = 0; always @(posedge clk) d = ~d; always_ff @(posedge clk) g <= a; always_ff @(posedge d) h <= g; endmodule
