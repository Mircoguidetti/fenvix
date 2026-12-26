// s8 always @* with memory read
module t(input clk, input [7:0] a, output logic [7:0] g); logic [7:0] m[4]; always_ff @(posedge clk) m[a[1:0]] <= a; always @* g = m[a[3:2]]; endmodule
